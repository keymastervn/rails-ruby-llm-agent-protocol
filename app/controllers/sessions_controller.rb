class SessionsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:create]
  
  def create
    begin
      if User.from_omniauth(request.env['omniauth.auth'])
        @user = User.from_omniauth(request.env['omniauth.auth'])
      else
        @user = User.create(
          uid: request.env['omniauth.auth']['uid'],
          provider: request.env['omniauth.auth']['provider'],
          email: request.env['omniauth.auth']['info']['email'],
          name: request.env['omniauth.auth']['info']['name']
        )
      end
      session[:user_id] = @user.id
      flash[:success] = "Welcome, #{@user.name}!"
      redirect_to root_path
    rescue => e
      flash[:warning] = "There was an error while trying to authenticate you: #{e.message}"
      redirect_to root_path
    end
  end

  def destroy
    session[:user_id] = nil
    flash[:success] = 'Signed out successfully!'
    redirect_to root_path
  end

  def failure
    flash[:warning] = "There was an error while trying to authenticate you: #{params[:message]}"
    redirect_to root_path
  end
end 