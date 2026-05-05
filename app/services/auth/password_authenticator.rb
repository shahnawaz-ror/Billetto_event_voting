module Auth
  class PasswordAuthenticator
    LOCAL_LOGIN_ID = ENV.fetch("APP_LOGIN_ID", "admin").freeze
    LOCAL_PASSWORD = ENV.fetch("APP_LOGIN_PASSWORD", "Pass@1234").freeze

    def initialize(login_id:, password:)
      @login_id = login_id.to_s.strip
      @password = password.to_s
    end

    def call
      return nil unless valid_login?
      return nil unless valid_password?

      CurrentUserResolver::User.new(id: LOCAL_LOGIN_ID, email: "#{LOCAL_LOGIN_ID}@local.app")
    end

    private

    attr_reader :login_id, :password

    def valid_login?
      ActiveSupport::SecurityUtils.secure_compare(login_id, LOCAL_LOGIN_ID)
    rescue ArgumentError
      false
    end

    def valid_password?
      ActiveSupport::SecurityUtils.secure_compare(password, LOCAL_PASSWORD)
    rescue ArgumentError
      false
    end
  end
end
