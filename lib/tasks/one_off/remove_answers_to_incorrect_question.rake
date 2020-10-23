# On October 20th 2020 we realised that the question below had the incorrect
# options entered into the spreadsheet. We're making the change to the database
# so that is has the correct options listed, however we need to blat any
# answers employees have given so far.
# 
namespace :one_off do
  desc 'Remove answers to the question about flexible working'
  task remove_answers: :environment do
    title = 'What do you think this organisation needs to improve to support '\
            'flexible working?'
    puts "Destroying answers to the question '#{title}'..."
    AggregatedAnswer.joins(:question)
                    .where(questions: { title: title })
                    .destroy_all
    puts 'Done!'
  end
end
