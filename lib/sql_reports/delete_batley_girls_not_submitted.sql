-- Query to DELETE all recent NOT SUBMITTED student surveys
-- from Batley Girls' High School under Batley Multi Academy Trust
--
-- WARNING: This will permanently delete data. Run the preview query first!
-- Run: lib/sql_reports/preview_batley_girls_not_submitted.sql
--
-- STEP 3: DELETION QUERY - Run this after verifying the preview queries
-- This deletes in the correct order to respect foreign key constraints:
-- 1. Answers (depend on submissions)
-- 2. Submissions (depend on student_surveys)
-- 3. Student Surveys (depend on students)

BEGIN;

-- Delete answers first
DELETE FROM answers
WHERE submission_id IN (
    SELECT sub.id
    FROM organisations o
    JOIN assessments a ON a.organisation_id = o.id
    JOIN locations loc ON loc.assessment_id = a.id
    JOIN submissions sub ON sub.assessment_id = a.id 
        AND sub.result_type = 'StudentSurvey'
        AND sub.location_id = loc.id
    WHERE (
        -- Match by trust name (cluster_chain_or_mat) or organisation name
        (
            o.cluster_chain_or_mat ILIKE '%Batley Multi Academy Trust%'
            OR o.name ILIKE '%Batley Multi Academy Trust%'
        )
        -- Match location name
        AND loc.name ILIKE '%Batley Girls'' High School%'
        -- Only NOT SUBMITTED surveys
        AND sub.submitted_at IS NULL
        -- Only from most recent assessment with student surveys launched
        AND a.student_survey_launched_at IS NOT NULL
        AND a.id = (
            SELECT a2.id 
            FROM assessments a2 
            WHERE a2.organisation_id = o.id 
                AND a2.student_survey_launched_at IS NOT NULL
            ORDER BY a2.created_at DESC 
            LIMIT 1
        )
    )
);

-- Delete submissions
DELETE FROM submissions
WHERE id IN (
    SELECT sub.id
    FROM organisations o
    JOIN assessments a ON a.organisation_id = o.id
    JOIN locations loc ON loc.assessment_id = a.id
    JOIN submissions sub ON sub.assessment_id = a.id 
        AND sub.result_type = 'StudentSurvey'
        AND sub.location_id = loc.id
    WHERE (
        -- Match by trust name (cluster_chain_or_mat) or organisation name
        (
            o.cluster_chain_or_mat ILIKE '%Batley Multi Academy Trust%'
            OR o.name ILIKE '%Batley Multi Academy Trust%'
        )
        -- Match location name
        AND loc.name ILIKE '%Batley Girls'' High School%'
        -- Only NOT SUBMITTED surveys
        AND sub.submitted_at IS NULL
        -- Only from most recent assessment with student surveys launched
        AND a.student_survey_launched_at IS NOT NULL
        AND a.id = (
            SELECT a2.id 
            FROM assessments a2 
            WHERE a2.organisation_id = o.id 
                AND a2.student_survey_launched_at IS NOT NULL
            ORDER BY a2.created_at DESC 
            LIMIT 1
        )
    )
);

-- Delete student surveys
DELETE FROM student_surveys
WHERE id IN (
    SELECT ss.id
    FROM organisations o
    JOIN assessments a ON a.organisation_id = o.id
    JOIN locations loc ON loc.assessment_id = a.id
    JOIN submissions sub ON sub.assessment_id = a.id 
        AND sub.result_type = 'StudentSurvey'
        AND sub.location_id = loc.id
    JOIN student_surveys ss ON ss.id = sub.result_id
    WHERE (
        -- Match by trust name (cluster_chain_or_mat) or organisation name
        (
            o.cluster_chain_or_mat ILIKE '%Batley Multi Academy Trust%'
            OR o.name ILIKE '%Batley Multi Academy Trust%'
        )
        -- Match location name
        AND loc.name ILIKE '%Batley Girls'' High School%'
        -- Only NOT SUBMITTED surveys
        AND sub.submitted_at IS NULL
        -- Only from most recent assessment with student surveys launched
        AND a.student_survey_launched_at IS NOT NULL
        AND a.id = (
            SELECT a2.id 
            FROM assessments a2 
            WHERE a2.organisation_id = o.id 
                AND a2.student_survey_launched_at IS NOT NULL
            ORDER BY a2.created_at DESC 
            LIMIT 1
        )
    )
);

-- Verify deletion
SELECT 
    o.name AS organisation_name,
    o.cluster_chain_or_mat AS trust_name,
    loc.name AS location_name,
    COUNT(DISTINCT ss.id) AS remaining_not_submitted_student_surveys
FROM organisations o
JOIN assessments a ON a.organisation_id = o.id
JOIN locations loc ON loc.assessment_id = a.id
LEFT JOIN submissions sub ON sub.assessment_id = a.id 
    AND sub.result_type = 'StudentSurvey'
    AND sub.location_id = loc.id
    AND sub.submitted_at IS NULL
LEFT JOIN student_surveys ss ON ss.id = sub.result_id
WHERE (
    (
        o.cluster_chain_or_mat ILIKE '%Batley Multi Academy Trust%'
        OR o.name ILIKE '%Batley Multi Academy Trust%'
    )
    AND loc.name ILIKE '%Batley Girls'' High School%'
    AND a.student_survey_launched_at IS NOT NULL
    AND a.id = (
        SELECT a2.id 
        FROM assessments a2 
        WHERE a2.organisation_id = o.id 
            AND a2.student_survey_launched_at IS NOT NULL
        ORDER BY a2.created_at DESC 
        LIMIT 1
    )
)
GROUP BY 
    o.name,
    o.cluster_chain_or_mat,
    loc.name
ORDER BY 
    o.name,
    loc.name;

-- If everything looks good, commit the transaction
-- COMMIT;

-- If something is wrong, rollback the transaction
-- ROLLBACK;

