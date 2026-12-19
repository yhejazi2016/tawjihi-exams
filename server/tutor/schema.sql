-- جداول المعلم الذكي. استوردها مرة واحدة من phpMyAdmin.
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS books (
    id          VARCHAR(64)  NOT NULL PRIMARY KEY,   -- مثل physics-12-1
    subject     VARCHAR(32)  NOT NULL,               -- نفس معرّف المادة في data/index.json
    title       VARCHAR(255) NOT NULL,
    grade       VARCHAR(32)  NOT NULL DEFAULT 'الثاني عشر',
    part        VARCHAR(32)  NULL,                   -- الجزء الأول / الثاني
    pdf_url     VARCHAR(512) NULL,                   -- رابط التحميل للطلاب
    pages       INT          NOT NULL DEFAULT 0,
    created_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY (subject)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- مقاطع نص الكتاب. norm هو النص بعد التطبيع (بدون تشكيل وبدون "ال") ويُبحث فيه.
CREATE TABLE IF NOT EXISTS chunks (
    id       INT AUTO_INCREMENT PRIMARY KEY,
    book_id  VARCHAR(64) NOT NULL,
    page     INT         NOT NULL,
    unit     VARCHAR(255) NULL,
    text     MEDIUMTEXT  NOT NULL,
    norm     MEDIUMTEXT  NOT NULL,
    KEY (book_id),
    FULLTEXT KEY ft_norm (norm)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- عدّاد الاستخدام اليومي لحماية الرصيد
CREATE TABLE IF NOT EXISTS usage_daily (
    day       DATE        NOT NULL,
    device    VARCHAR(64) NOT NULL,
    questions INT         NOT NULL DEFAULT 0,
    in_tokens  BIGINT     NOT NULL DEFAULT 0,
    out_tokens BIGINT     NOT NULL DEFAULT 0,
    PRIMARY KEY (day, device)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
