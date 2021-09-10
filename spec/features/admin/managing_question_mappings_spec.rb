require "rails_helper"

RSpec.describe "When managing question mappings", type: :feature do
  let(:admin) { create :admin, :previously_signed_in }
  let!(:question_1) { create :question, :likert }
  let!(:question_2) { create :question, :likert }
  let!(:section) { create :section, :business_employee }
  let(:survey) { section.survey }

  before do
    admin_sign_in_and_otp admin
    question_1.section.survey.update!(
      created_at: 1.year.ago,
      draft: false
    )
    question_2.section.survey.update!(
      created_at: 1.year.ago,
      draft: false
    )
  end

  it "can create, update and remove a likert question mapping" do
    visit admins_survey_path(survey)
    click_link I18n.t("admins.surveys.show.new_likert_question")

    # Fill mandatory fields
    fill_in "question_title", with: "A new question title"
    fill_in "question_help", with: "Some help text"

    # Fill in Mapping fields
    select question_1.survey.name, from: "old_question_survey"
    fill_in "old_question", with: question_1.number_as_text
    click_button "commit"

    # Visit edit page
    within ".test-question" do
      click_link "Edit"
    end

    # Check the mapping was saved
    expect(page).to have_select("old_question_survey", selected: question_1.survey.name)
    expect(page).to have_field("old_question", with: question_1.number_as_text)

    # Change the Mapping
    select question_2.survey.name, from: "old_question_survey"
    fill_in "old_question", with: question_2.number_as_text
    click_button "commit"

    # Revisit the edit page to check the changes have been saved
    within ".test-question" do
      click_link "Edit"
    end
    expect(page).to have_select("old_question_survey", selected: question_2.survey.name)
    expect(page).to have_field("old_question", with: question_2.number_as_text)

    # Nil the mapping
    select question_2.survey.name, from: "old_question_survey"
    fill_in "old_question", with: ""
    click_button "commit"

    # Revisit the edit page to check the changes have been saved
    within ".test-question" do
      click_link "Edit"
    end
    expect(page).to_not have_select("old_question_survey", selected: question_2.survey.name)
    expect(page).to_not have_field("old_question", with: question_2.number_as_text)
  end

  context "cannot map" do
    context "when creating a question" do
      it "to one that does not exist" do
        visit admins_survey_path(survey)
        click_link I18n.t("admins.surveys.show.new_likert_question")

        # Fill mandatory fields
        fill_in "question_title", with: "A new question title"
        fill_in "question_help", with: "Some help text"

        # Fill in Mapping fields with invalid data
        select question_1.survey.name, from: "old_question_survey"
        fill_in "old_question", with: "0.#{Question.maximum(:number) + 1}"
        click_button "commit"

        expect(page).to have_content "Could not map this question to #{question_1.survey.name}: Question 0.#{Question.maximum(:number) + 1}"
        expect(page).to_not have_content "Question created"

        # Fill in Mapping fields valid data
        fill_in "old_question", with: question_1.number_as_text
        click_button "commit"

        expect(page).to_not have_content "Could not map this question to #{question_1.survey.name}: Question 0.#{Question.maximum(:number) + 1}"
        expect(page).to have_content "Question created"
      end

      it "to a value that is invalid" do
        visit admins_survey_path(survey)
        click_link I18n.t("admins.surveys.show.new_likert_question")

        # Fill mandatory fields
        fill_in "question_title", with: "A new question title"
        fill_in "question_help", with: "Some help text"

        # Fill in Mapping fields with invalid data
        select question_1.survey.name, from: "old_question_survey"
        fill_in "old_question", with: "INVALID_QUESTION"
        click_button "commit"

        expect(page).to have_content "INVALID_QUESTION is not a valid question number"
        expect(page).to_not have_content "Question created"
        expect(page).to have_select("old_question_survey", selected: question_1.survey.name)
      end
    end

    context "when updating a question" do
      let!(:question_new) { create :question, :likert }

      before do
        question_new.update!(old_question: question_1)
      end

      it "to one that does not exist" do
        visit admins_survey_path(question_new.survey)

        # Revisit the edit page to check the changes have been saved
        within ".test-question" do
          click_link "Edit"
        end
        fill_in "old_question", with: "0.#{Question.maximum(:number) + 1}"
        click_button "commit"

        expect(page).to have_content "Could not map this question to #{question_1.survey.name}: Question 0.#{Question.maximum(:number) + 1}"
        expect(page).to_not have_content "Question updated"

        # Fill in Mapping fields
        fill_in "old_question", with: question_1.number_as_text
        click_button "commit"

        expect(page).to_not have_content "Could not map this question to #{question_1.survey.name}: Question 0.#{Question.maximum(:number) + 1}"
        expect(page).to have_content "Question updated"
      end

      it "to a value that is invalid" do
        visit admins_survey_path(question_new.survey)

        # Revisit the edit page to check the changes have been saved
        within ".test-question" do
          click_link "Edit"
        end
        fill_in "old_question", with: "INVALID_QUESTION"
        click_button "commit"

        expect(page).to have_content "INVALID_QUESTION is not a valid question number"
        expect(page).to_not have_content "Question updated"
        expect(page).to have_select("old_question_survey", selected: question_1.survey.name)
      end
    end
  end
end
