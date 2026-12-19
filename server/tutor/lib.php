<?php
// Shared helpers for the tutor endpoints.

declare(strict_types=1);

require __DIR__ . '/vendor/autoload.php';

function config(): array
{
    static $config = null;
    if ($config === null) {
        $path = __DIR__ . '/config.php';
        if (!is_file($path)) {
            fail(500, 'الخادم غير مُعدّ بعد (config.php مفقود)');
        }
        $config = require $path;
    }
    return $config;
}

function db(): PDO
{
    static $pdo = null;
    if ($pdo === null) {
        $c = config()['db'];
        $pdo = new PDO(
            "mysql:host={$c['host']};dbname={$c['name']};charset=utf8mb4",
            $c['user'],
            $c['pass'],
            [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC],
        );
    }
    return $pdo;
}

/** CORS for the web build, and JSON content type. Ends preflight requests. */
function start_json(): void
{
    $origin = $_SERVER['HTTP_ORIGIN'] ?? '';
    if ($origin !== '' && in_array($origin, config()['allowed_origins'], true)) {
        header("Access-Control-Allow-Origin: $origin");
        header('Vary: Origin');
        header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
        header('Access-Control-Allow-Headers: Content-Type');
        header('Access-Control-Max-Age: 86400');
    }
    if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
        http_response_code(204);
        exit;
    }
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store');
}

function respond(array $body, int $status = 200): never
{
    http_response_code($status);
    echo json_encode($body, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

function fail(int $status, string $message): never
{
    respond(['error' => $message], $status);
}

/**
 * Light Arabic normaliser used for both indexing and searching.
 * Must stay identical to normalize() in tool/ingest_book.py.
 */
function normalize_ar(string $text): string
{
    $text = preg_replace('/[\x{064B}-\x{065F}\x{0670}\x{0640}]/u', '', $text);
    $text = strtr($text, [
        'أ' => 'ا', 'إ' => 'ا', 'آ' => 'ا', 'ٱ' => 'ا',
        'ة' => 'ه', 'ى' => 'ي', 'ؤ' => 'و', 'ئ' => 'ي',
        '٠' => '0', '١' => '1', '٢' => '2', '٣' => '3', '٤' => '4',
        '٥' => '5', '٦' => '6', '٧' => '7', '٨' => '8', '٩' => '9',
    ]);
    $text = mb_strtolower($text, 'UTF-8');
    $tokens = preg_split('/[^\p{L}\p{N}]+/u', $text, -1, PREG_SPLIT_NO_EMPTY);
    $out = [];
    foreach ($tokens as $t) {
        foreach (['وال', 'بال', 'فال', 'كال', 'لل', 'ال'] as $prefix) {
            if (str_starts_with($t, $prefix) && mb_strlen($t, 'UTF-8') - mb_strlen($prefix, 'UTF-8') >= 2) {
                $t = mb_substr($t, mb_strlen($prefix, 'UTF-8'), null, 'UTF-8');
                break;
            }
        }
        $out[] = $t;
    }
    return implode(' ', $out);
}

/**
 * Full-text search over textbook chunks. Returns up to $limit passages.
 * @return list<array{book_id:string,title:string,page:int,unit:?string,text:string}>
 */
function search_chunks(string $query, ?string $subject, int $limit = 5): array
{
    $words = array_unique(array_filter(
        explode(' ', normalize_ar($query)),
        fn($w) => mb_strlen($w, 'UTF-8') >= 3,
    ));
    if (!$words) {
        return [];
    }
    // OR of prefix matches, ranked by MySQL relevance.
    $boolean = implode(' ', array_map(fn($w) => preg_replace('/[+\-<>()~*"@]/', '', $w) . '*', $words));
    $sql = 'SELECT c.book_id, b.title, c.page, c.unit, c.text,
                   MATCH(c.norm) AGAINST (:q1 IN BOOLEAN MODE) AS score
            FROM chunks c JOIN books b ON b.id = c.book_id
            WHERE MATCH(c.norm) AGAINST (:q2 IN BOOLEAN MODE)'
        . ($subject ? ' AND b.subject = :subject' : '')
        . ' ORDER BY score DESC LIMIT ' . (int) $limit;
    $stmt = db()->prepare($sql);
    $params = [':q1' => $boolean, ':q2' => $boolean];
    if ($subject) {
        $params[':subject'] = $subject;
    }
    $stmt->execute($params);
    return array_map(fn($r) => [
        'book_id' => $r['book_id'],
        'title' => $r['title'],
        'page' => (int) $r['page'],
        'unit' => $r['unit'],
        'text' => $r['text'],
    ], $stmt->fetchAll());
}

/** Throws a 429 when the device or the whole service is over today's limit. */
function check_quota(string $device): void
{
    $c = config();
    $today = date('Y-m-d');
    $stmt = db()->prepare('SELECT COALESCE(SUM(questions),0) AS total,
                                  COALESCE(SUM(CASE WHEN device = ? THEN questions END),0) AS mine
                           FROM usage_daily WHERE day = ?');
    $stmt->execute([$device, $today]);
    $row = $stmt->fetch();
    if ((int) $row['mine'] >= $c['max_questions_per_device_per_day']) {
        fail(429, 'وصلت إلى الحد اليومي للأسئلة. عُد غداً إن شاء الله');
    }
    if ((int) $row['total'] >= $c['max_questions_per_day_total']) {
        fail(429, 'المعلم مشغول جداً اليوم. حاول لاحقاً');
    }
}

function record_usage(string $device, int $in, int $out): void
{
    db()->prepare('INSERT INTO usage_daily (day, device, questions, in_tokens, out_tokens)
                   VALUES (?, ?, 1, ?, ?)
                   ON DUPLICATE KEY UPDATE questions = questions + 1,
                       in_tokens = in_tokens + VALUES(in_tokens), out_tokens = out_tokens + VALUES(out_tokens)')
        ->execute([date('Y-m-d'), $device, $in, $out]);
}
