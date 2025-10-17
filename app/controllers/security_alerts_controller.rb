class SecurityAlertsController < ApplicationController
  # Allow unauthenticated access for external security alerts
  allow_unauthenticated_access only: [:create]
  
  # Skip CSRF protection for security alerts (they come from external systems)
  skip_before_action :verify_authenticity_token, only: [:create]
  
  def create
    # Validate the request has the required parameters
    unless params[:alert_type].present? && params[:ip_address].present?
      render json: { error: "Missing required parameters" }, status: :bad_request
      return
    end
    
    # Find the security alerts room
    room = find_security_alerts_room
    return render json: { error: "Security alerts room not found" }, status: :not_found unless room
    
    # Create the security alert message
    message_body = build_security_alert_message(
      alert_type: params[:alert_type],
      ip_address: params[:ip_address],
      path: params[:path],
      rule: params[:rule],
      severity: params[:severity] || 'warning'
    )
    
    # Create the message in the security alerts room
    message = room.messages.create!(
      body: message_body,
      creator: find_or_create_security_bot
    )
    
    # Broadcast the message to the room
    message.broadcast_create
    
    render json: { 
      success: true, 
      message_id: message.id,
      room_id: room.id 
    }
    
  rescue => e
    Rails.logger.error "Failed to create security alert: #{e.message}"
    render json: { error: "Internal server error" }, status: :internal_server_error
  end
  
  private
  
  def find_security_alerts_room
    # Try to find the room by the configured ID first
    if Rails.configuration.respond_to?(:x) && Rails.configuration.x.security_alerts_room_id
      Room.find_by(id: Rails.configuration.x.security_alerts_room_id)
    else
      # Fallback to finding by name
      Room.find_by(name: "Security Alerts")
    end
  end
  
  def find_or_create_security_bot
    # Find or create a bot user for security alerts
    bot = User.find_by(email_address: "security-bot@system.local")
    
    if bot.nil?
      bot = User.create!(
        name: "Security Bot",
        email_address: "security-bot@system.local",
        bot: true
      )
    end
    
    bot
  end
  
  def build_security_alert_message(alert_type:, ip_address:, path:, rule:, severity:)
    emoji = case severity
            when 'error' then '🚨'
            when 'warning' then '⚠️'
            else 'ℹ️'
            end
    
    timestamp = Time.current.strftime('%Y-%m-%d %H:%M:%S UTC')
    
    case alert_type
    when 'throttle'
      "#{emoji} **Rate Limit Exceeded**\n" \
      "**IP:** `#{ip_address}`\n" \
      "**Path:** `#{path}`\n" \
      "**Rule:** `#{rule}`\n" \
      "**Time:** #{timestamp}"
    when 'blocklist'
      "#{emoji} **IP Blocked**\n" \
      "**IP:** `#{ip_address}`\n" \
      "**Path:** `#{path}`\n" \
      "**Rule:** `#{rule}`\n" \
      "**Time:** #{timestamp}"
    when 'failed_login'
      "#{emoji} **Failed Login Attempts**\n" \
      "**IP:** `#{ip_address}`\n" \
      "**Path:** `#{path}`\n" \
      "**Rule:** `#{rule}`\n" \
      "**Time:** #{timestamp}"
    else
      "#{emoji} **Security Alert**\n" \
      "**Type:** #{alert_type}\n" \
      "**IP:** `#{ip_address}`\n" \
      "**Path:** `#{path}`\n" \
      "**Rule:** `#{rule}`\n" \
      "**Time:** #{timestamp}"
    end
  end
end
