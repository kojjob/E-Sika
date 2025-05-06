class UserConstraint
  def matches?(request)
    return false unless request.session[:user_id]

    # Make sure User model is loaded
    begin
      user_class = User
    rescue NameError
      return false
    end

    # Find user by ID
    user = user_class.find_by(id: request.session[:user_id])
    user.present?
  rescue => e
    # Log error and return false for safety
    Rails.logger.error("Error in UserConstraint: #{e.message}")
    false
  end
end
