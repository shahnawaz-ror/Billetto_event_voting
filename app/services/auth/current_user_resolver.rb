module Auth
  class CurrentUserResolver
    User = Struct.new(:id, :email, keyword_init: true)

    def initialize(request:, session:)
      @request = request
      @session = session
    end

    def call
      return User.new(id: session_user_id, email: session_user_email) if session_user_id.present?
      return User.new(id: header_user_id, email: nil) if header_user_id.present?
      return User.new(id: token_user_id, email: nil) if token_user_id.present?

      nil
    end

    private

    attr_reader :request, :session

    def session_user_id
      session[:user_id]
    end

    def session_user_email
      session[:user_email]
    end

    def header_user_id
      request.headers["X-User-Id"].presence
    end

    def token_user_id
      token = request.headers["Authorization"].to_s.delete_prefix("Bearer ").presence
      Auth::ClerkAuthenticator.new(token: token).call
    end
  end
end
