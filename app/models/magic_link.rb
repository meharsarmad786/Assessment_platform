# A class to represent an instance of a magic link, these are JWT-based links
# that can be used to validate a user's email address by sending them in an
# email and instructing the user to follow the link within a certain time
# period.
class MagicLink

  ALGORITHM = 'HS256'.freeze
  EXPIRES_IN = 5.minutes

  DECODE_OPTIONS = {
    verify_iat: true,
    algorithm: ALGORITHM
  }.freeze

  # Returns a token that can be added to a URL parameter.
  def self.for(email, organisation)
    payload = {
      email: email,
      organisation_id: organisation.id,
      iat: Time.now.to_i,
      exp: EXPIRES_IN.from_now.to_i
    }

    JWT.encode payload, secret, ALGORITHM
  end

  # Checks a token is valid & returns the data encoded in it (see above).
  def self.validate(token)
    result = JWT.decode token, secret, true, DECODE_OPTIONS
    result[0]
  rescue => e
    Rollbar.warn e
    # TODO: May want to separately rescue JWT::ExpiredSignature and handle
    # via frindlier error. Or maybe we just have a generic error message that
    # mentions the link may have expired.
    unless Rails.env.test?  # These are annoying in test output
      warn e
      warn e.backtrace
    end
    return nil
  end

  private
  def self.secret
    # Use the default Rails secret, also used for cookies and Devise stuff
    Rails.application.secret_key_base
  end
end
