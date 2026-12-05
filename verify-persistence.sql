-- Run from an EC2 instance inside the protected VPC subnet via SSM Session Manager:
-- mysql -h <YOUR_AURORA_CLUSTER_ENDPOINT> -u admin -p -D WPDatabase < verify-persistence.sql

USE WPDatabase;

-- 1. Verify published WordPress posts stored in Aurora MySQL
SELECT ID, post_title, post_content, post_status, post_date
FROM wp_posts
WHERE post_type = 'post'
ORDER BY ID DESC;

-- 2. Verify uploaded media attachments metadata
SELECT ID, post_title, post_mime_type, guid
FROM wp_posts
WHERE post_type = 'attachment'
ORDER BY ID DESC;
