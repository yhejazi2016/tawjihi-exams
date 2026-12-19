<?php
// GET /tutor/books.php[?subject=physics]
// Response: {"books": [{"id", "subject", "title", "grade", "part", "pdf_url", "pages", "searchable"}]}

declare(strict_types=1);

require __DIR__ . '/lib.php';

start_json();

$subject = $_GET['subject'] ?? null;
if ($subject !== null && !preg_match('/^[a-z_-]{2,32}$/', $subject)) {
    fail(400, 'مادة غير صالحة');
}

$sql = 'SELECT b.id, b.subject, b.title, b.grade, b.part, b.pdf_url, b.pages,
               EXISTS(SELECT 1 FROM chunks c WHERE c.book_id = b.id) AS searchable
        FROM books b' . ($subject ? ' WHERE b.subject = ?' : '') . ' ORDER BY b.subject, b.id';
$stmt = db()->prepare($sql);
$stmt->execute($subject ? [$subject] : []);

header('Cache-Control: public, max-age=600');
respond(['books' => array_map(fn($b) => [
    'id' => $b['id'],
    'subject' => $b['subject'],
    'title' => $b['title'],
    'grade' => $b['grade'],
    'part' => $b['part'],
    'pdf_url' => $b['pdf_url'],
    'pages' => (int) $b['pages'],
    'searchable' => (bool) $b['searchable'],
], $stmt->fetchAll())]);
