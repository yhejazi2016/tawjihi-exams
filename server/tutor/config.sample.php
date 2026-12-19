<?php
// انسخ هذا الملف إلى config.php واملأ القيم. لا ترفع config.php إلى GitHub أبداً.
return [
    // مفتاح Claude API من https://platform.claude.com/settings/keys
    'anthropic_api_key' => 'sk-ant-...',

    // النموذج المستخدم. claude-opus-5-5 هو الأدق.
    // claude-haiku-5-5 أرخص بكثير (حوالي 40 مرة) وأضعف في الشرح.
    'model' => 'claude-opus-5-5',
    'effort' => 'medium', // low | medium | high

    // قاعدة بيانات MySQL من cPanel
    'db' => [
        'host' => 'localhost',
        'name' => 'cpaneluser_tutor',
        'user' => 'cpaneluser_tutor',
        'pass' => '',
    ],

    // حماية الرصيد
    'max_questions_per_device_per_day' => 30,
    'max_questions_per_day_total' => 2000,
    'max_message_chars' => 2000,
    'max_history_messages' => 12,

    // المواقع المسموح لها باستدعاء الخادم من المتصفح (نسخة الويب)
    'allowed_origins' => [
        'https://yhejazi2016.github.io',
    ],
];
