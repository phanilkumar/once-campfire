# Security Alerts Configuration
# This initializer sets up a dedicated room for security alerts

Rails.application.configure do
  # Create a security alerts room if it doesn't exist
  config.after_initialize do
    begin
      # Find or create a security alerts room
      security_room = Room.find_by(name: "Security Alerts")
      
      if security_room.nil?
        Rails.logger.info "Creating Security Alerts room..."
        security_room = Rooms::Open.create!(
          name: "Security Alerts",
          creator: User.first || User.create!(name: "System", email_address: "system@example.com")
        )
        Rails.logger.info "Security Alerts room created with ID: #{security_room.id}"
      else
        Rails.logger.info "Security Alerts room already exists with ID: #{security_room.id}"
      end
      
      # Store the room ID in a configuration variable for easy access
      Rails.configuration.x.security_alerts_room_id = security_room.id
      
    rescue => e
      Rails.logger.error "Failed to create Security Alerts room: #{e.message}"
    end
  end
end
