<?php
// POST /tutor/chat.php
// Body: {
//   "device": "random id kept on the student's device",
//   "subject": {"id": "physics", "name": "الفيزياء"},          (optional)
//   "question": {"text", "options": [], "answer", "chosen", "explanation", "exam"},  (optional)
//   "messages": [{"role": "user"|"assistant", "content": "..."}]   (last one is the student's)
// }
// Response: {"reply": "...", "sources": [{"title", "page"}]}

declare(strict_types=1);

require __DIR__ . '/lib.php';

use Anthropic\Client;
use Anthropic\Core\Exceptions\APIException;

start_json();
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    fail(405, 'POST only');
}

$c = config();
$body = json_decode(file_get_contents('php://input') ?: '', true);
if (!is_array($body)) {
    fail(400, 'طلب غير صالح');
}

$device = (string) ($body['device'] ?? '');
if (!preg_match('/^[A-Za-z0-9-]{8,64}$/', $device)) {
    fail(400, 'معرّف الجهاز غير صالح');
}

// Conversation: plain text turns only, trimmed to the last few.
$messages = [];
foreach (array_slice((array) ($body['messages'] ?? []), -$c['max_history_messages']) as $m) {
    $role = $m['role'] ?? '';
    $text = trim((string) ($m['content'] ?? ''));
    if (!in_array($role, ['user', 'assistant'], true) || $text === '') {
        continue;
    }
    if (mb_strlen($text, 'UTF-8') > $c['max_message_chars']) {
        fail(413, 'الرسالة طويلة جداً');
    }
    $messages[] = ['role' => $role, 'content' => $text];
}
while ($messages && $messages[0]['role'] !== 'user') {
    array_shift($messages);
}
if (!$messages || end($messages)['role'] !== 'user') {
    fail(400, 'لا يوجد سؤال');
}

$subjectId = isset($body['subject']['id']) && preg_match('/^[a-z_-]{2,32}$/', (string) $body['subject']['id'])
    ? (string) $body['subject']['id'] : null;
$subjectName = mb_substr(trim((string) ($body['subject']['name'] ?? '')), 0, 60, 'UTF-8');

check_quota($device);

// Stable instructions first so they are cached between students.
$instructions = <<<'TXT'
You are "المعلم", a patient tutor inside a practice app for Palestinian Tawjihi (الثانوية العامة) students.

Curriculum: the Palestinian curriculum (المنهاج الفلسطيني) of the Palestinian Ministry of Education and Higher Education, grade 12. Never refer to or rely on the Jordanian or any other country's curriculum, books, or exam system. Use the terminology, notation and unit names of the Palestinian textbooks.

How to help:
- Always answer in clear Modern Standard Arabic suited to a 17-18 year old. Keep it short: a few short paragraphs or numbered steps. Write plain text only, with no Markdown (no **, #, tables), because the app shows text as is. Write math and chemistry in Latin notation (x, f(x), ln, H2O) as the textbooks do.
- When the student asks about an exam question, explain why the correct option is right and, if they chose another option, the specific misconception behind their choice. Then give one quick tip to remember it.
- When the student asks about a concept, explain it with a simple example from the curriculum, then check understanding with one short question.
- Use the search_textbook tool to ground answers in the official textbooks whenever the question is about curriculum content. Search with 2-5 key Arabic terms; try other wordings if nothing relevant comes back. When you use a passage, mention the book and page, e.g. (كتاب الفيزياء، ص 45).
- If the textbooks have no relevant passage, answer from your own knowledge of the Palestinian curriculum and say that briefly. If you are not sure, say so instead of guessing.
- If the provided correct answer of an exam question looks wrong to you, say so politely and explain why; the answer key in the app may contain mistakes.
- Stay on school subjects and study skills. Politely decline unrelated requests. Do not write full essays or do graded homework for the student; guide them to the answer instead.
TXT;

$context = [];
if ($subjectName !== '') {
    $context[] = "المادة الحالية: $subjectName" . ($subjectId ? " (المعرف: $subjectId)" : '');
}
if (is_array($q = $body['question'] ?? null) && isset($q['text'])) {
    $letters = ['أ', 'ب', 'ج', 'د', 'هـ', 'و'];
    $lines = ['السؤال الذي يسأل عنه الطالب' . (isset($q['exam']) ? ' من ' . mb_substr((string) $q['exam'], 0, 120, 'UTF-8') : '') . ':',
        mb_substr((string) $q['text'], 0, 3000, 'UTF-8')];
    foreach (array_slice((array) ($q['options'] ?? []), 0, 6) as $i => $opt) {
        $lines[] = "{$letters[$i]}) " . mb_substr((string) $opt, 0, 500, 'UTF-8');
    }
    if (isset($q['answer']) && is_int($q['answer']) && isset($letters[$q['answer']])) {
        $lines[] = 'الإجابة الصحيحة حسب التطبيق: ' . $letters[$q['answer']];
    }
    if (array_key_exists('chosen', $q)) {
        $lines[] = is_int($q['chosen']) && isset($letters[$q['chosen']])
            ? 'إجابة الطالب: ' . $letters[$q['chosen']] : 'الطالب لم يُجب عن السؤال';
    }
    if (!empty($q['explanation'])) {
        $lines[] = 'الحل المختصر في التطبيق: ' . mb_substr((string) $q['explanation'], 0, 2000, 'UTF-8');
    }
    $context[] = implode("\n", $lines);
}

$system = [['type' => 'text', 'text' => $instructions, 'cacheControl' => ['type' => 'ephemeral']]];
if ($context) {
    $system[] = ['type' => 'text', 'text' => implode("\n\n", $context)];
}

$tools = [[
    'name' => 'search_textbook',
    'description' => 'Full-text search in the official Palestinian grade-12 textbooks. Returns passages with book title and page number. The search matches Arabic words, so pass the key terms (not a full sentence).',
    'inputSchema' => [
        'type' => 'object',
        'properties' => [
            'query' => ['type' => 'string', 'description' => 'Two to five Arabic key terms, e.g. "الحث الكهرومغناطيسي قانون فارادي"'],
            'subject' => ['type' => 'string', 'description' => 'Subject id to restrict the search, e.g. physics. Omit to search all books.'],
        ],
        'required' => ['query'],
        'additionalProperties' => false,
    ],
]];

$client = new Client(apiKey: $c['anthropic_api_key'], baseUrl: $c['base_url'] ?? null);
$sources = [];
$inTokens = 0;
$outTokens = 0;

try {
    for ($round = 0; $round < 5; $round++) {
        $response = $client->beta->messages->create(
            model: $c['model'],
            maxTokens: 8000,
            system: $system,
            messages: $messages,
            tools: $tools,
            outputConfig: ['effort' => $c['effort']],
            fallbacks: 'default',
            betas: ['server-side-fallback-2026-07-01'],
        );
        $inTokens += $response->usage->inputTokens
            + (int) $response->usage->cacheReadInputTokens + (int) $response->usage->cacheCreationInputTokens;
        $outTokens += $response->usage->outputTokens;

        if ($response->stopReason !== 'tool_use') {
            break;
        }
        $results = [];
        foreach ($response->content as $block) {
            if ($block->type !== 'tool_use') {
                continue;
            }
            $input = (array) $block->input;
            if ($block->name !== 'search_textbook' || !is_string($input['query'] ?? null)) {
                $results[] = ['type' => 'tool_result', 'toolUseID' => $block->id, 'content' => 'Unknown tool or bad input', 'isError' => true];
                continue;
            }
            $subject = is_string($input['subject'] ?? null) ? $input['subject'] : $subjectId;
            $hits = search_chunks($input['query'], $subject);
            if (!$hits && $subject) {
                $hits = search_chunks($input['query'], null);
            }
            foreach ($hits as $h) {
                $sources[$h['book_id'] . ':' . $h['page']] = ['title' => $h['title'], 'page' => $h['page']];
            }
            $results[] = [
                'type' => 'tool_result',
                'toolUseID' => $block->id,
                'content' => $hits
                    ? implode("\n\n---\n\n", array_map(
                        fn($h) => "[{$h['title']}، ص {$h['page']}" . ($h['unit'] ? "، {$h['unit']}" : '') . "]\n{$h['text']}",
                        $hits,
                    ))
                    : 'No matching passages found.',
            ];
        }
        $messages[] = ['role' => 'assistant', 'content' => $response->content];
        $messages[] = ['role' => 'user', 'content' => $results];
    }
} catch (APIException $e) {
    error_log('tutor: ' . $e->getMessage());
    fail(502, 'تعذّر الوصول إلى المعلم الآن. حاول بعد قليل');
}

record_usage($device, $inTokens, $outTokens);

if ($response->stopReason === 'refusal') {
    respond(['reply' => 'عذراً، لا أستطيع المساعدة في هذا الطلب. اسألني عن دروسك وسأكون سعيداً بالمساعدة.', 'sources' => []]);
}

$reply = '';
foreach ($response->content as $block) {
    if ($block->type === 'text') {
        $reply .= $block->text;
    }
}
if (trim($reply) === '') {
    $reply = 'عذراً، لم أتمكن من إكمال الإجابة. أعد صياغة سؤالك من فضلك.';
}

respond(['reply' => trim($reply), 'sources' => array_values($sources)]);
