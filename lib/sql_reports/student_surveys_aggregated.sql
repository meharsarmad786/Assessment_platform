-- This query is used to extract the aggregated student survey data

select
    -- school and survey metadata
    schools.name as school_name,
    surveys.name as survey_name,

    -- assessment metadata
    assays.student_survey_launched_at as assessment_student_survey_launched_at,
    assays.num_of_respondents as assessment_num_of_respondents,

    -- assays.gender_pay_gap as assessment_gender_pay_gap,
    -- assays.female_led as assessment_female_led,
    -- assays.equal_leadership as assessment_equal_leadership,
    -- assays.equal_management as assessment_equal_management,
    -- assays.mark as assessment_mark,
    -- assays.age_phase as assessment_age_phase,
    -- assays.students_on_role as assessment_students_on_role,
    -- assays.full_time_staff as assessment_full_time_staff,
    -- assays.part_time_staff as assessment_part_time_staff,
    -- assays.focusing_on_whole_setting as assessment_focusing_on_whole_setting,
    -- assays.existing_equalities_policy as assessment_existing_equalities_policy,

    -- section and question metadata
    sections.title as section_title,

    case
        when pq.number is null then sections.number || '.' || q.number::text
        else sections.number || '.' || pq.number::text || '.' || q.number::text
    end as question_number,

    q.title as question_title,

    case q.response_type
        when 0 then 'likert'
        when 2 then 'tick'
        when 3 then 'likert_na'
    end as question_type,


    -- aggregate responses

    aans.num_of_responses as responses_count,

    case
        when q.response_type in (0, 3) -- likert, likert_na

        then 
            case answer_value_chosen_option::text
                when '0' then 'strongly_disagree'
                when '1' then 'disagree'
                when '2' then 'neutral'
                when '3' then 'agree'
                when '4' then 'strongly_agree'
                when '5' then 'na'
            end

        when q.response_type = 2 -- tick
        then 'NOT_SHOWN'
    
    end as responses_chosen_option,

    --	aggregated demographic data

    case aans.sex
        when 0 then 'boy'
        when 1 then 'girl'
        when 2 then 'intersex'
        when 3 then 'prefer_not_to_say'
        when 4 then 'not_listed'
        when 5 then 'none'
    end as aggregated_sex,

    CASE 
        WHEN aans.ethnic_group_json IS NOT NULL THEN 
            array_to_string(aans.ethnic_group_json, ', ')
        ELSE
            CASE aans.ethnic_group
                when 0 then 'other_arab'
                when 1 then 'asian_or_asian_british'
                when 2 then 'black_african_caribbean_or_black_british'
                when 3 then 'indigenous'
                when 4 then 'mixed_other'
                when 5 then 'white_any'
                when 6 then 'other_other'
                when 7 then 'prefer_not_to_say'
            END
    END as aggregated_ethnic_group,

    case aans.identifies_disability_as
        when 0 then 'physical'
        when 1 then 'invisible'
        when 2 then 'chronic'
        when 3 then 'neurodivergence'
        when 4 then 'learning'
        when 5 then 'mental_health'
        when 6 then 'other'
        when 7 then 'prefer_not_to_say'
        when 8 then 'none'
    end as aggregated_identifies_disability_as,

    case aans.religion
        when 0 then 'none'
        when 1 then 'muslim'
        when 2 then 'hindu'
        when 3 then 'buddhist'
        when 4 then 'christian'
        when 5 then 'jewish'
        when 6 then 'prefer_not_to_say'
        when 7 then 'other'
        when 8 then 'sikh'
    end as aggregated_religion,

    case aans.age_group
        when 0 then 'group_a'
        when 1 then 'group_b'
        when 2 then 'group_c'
        when 3 then 'group_d'
        when 4 then 'group_e'
        when 5 then 'group_f'
        when 6 then 'prefer_not_to_say'
        when 7 then 'group_g'
    end as aggregated_age_group,

    case aans.parental_status
        when 0 then 'carer'
        when 1 then 'none'
        when 2 then 'prefer_not_to_say'
        when 3 then 'parent_or_guardian'
    end as aggregated_parental_status,

    case aans.single_parent
        when 0 then 'yes'
        when 1 then 'no'
        when 2 then 'prefer_not_to_say'
    end as aggregated_single_parent,

    case aans.socio_economic_status
        when 0 then 'never_lower'
        when 1 then 'currently_lower'
        when 2 then 'previously_lower'
        when 3 then 'prefer_not_to_say'
    end as aggregated_socio_economic_status,

    aans.comments as aggregated_comments,

    -- New enhanced demographic fields
    aans.ethnic_group_json as aggregated_ethnic_group_json,
    aans.disability_conditions as aggregated_disability_conditions,
    aans.sex_not_listed_text as aggregated_sex_not_listed_text,
    aans.pronouns_other_text as aggregated_pronouns_other_text,
    aans.ethnic_group_other_text as aggregated_ethnic_group_other_text

from aggregated_answers aans

inner join assessments assays on aans.assessment_id = assays.id
inner join organisations schools on schools.id = assays.organisation_id
inner join questions q on q.id = aans.question_id
inner join sections on sections.id = q.section_id
inner join surveys on surveys.id = sections.survey_id and surveys.respondent_type = 2
left join questions pq on q.parent_question_id = pq.id

order by
    school_name,
    assays.id,
    question_number,
    aans.num_of_responses desc
;