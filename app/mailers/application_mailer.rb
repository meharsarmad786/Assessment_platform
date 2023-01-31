class ApplicationMailer < ActionMailer::Base
  default from: ENV['EMAIL_PRODUCTION']
  layout 'mailer'
end
