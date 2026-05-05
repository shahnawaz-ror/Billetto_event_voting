class SessionsController < ApplicationController
  def new
    redirect_to events_path, notice: "Already signed in." if user_signed_in?
  end

  def create
    user = Auth::PasswordAuthenticator.new(
      login_id: params[:login_id],
      password: params[:password]
    ).call

    if user
      session[:user_id] = user.id
      session[:user_email] = user.email
      redirect_to events_path, notice: "Signed in successfully."
    else
      flash.now[:alert] = "Invalid credentials."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to login_path, notice: "Signed out."
  end
end
