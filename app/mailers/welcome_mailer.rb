class WelcomeMailer < ApplicationMailer
  def welcome(user, password)
    @user     = user
    @password = password
    mail to: user.email, subject: "Welcome to SCS Asset EMS"
  end
end
