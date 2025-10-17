namespace :security_alerts do
  desc "Set up security alerts room and bot"
  task setup: :environment do
    puts "Setting up Security Alerts integration..."
    
    # Create or find the security alerts room
    room = Room.find_by(name: "Security Alerts")
    
    if room.nil?
      puts "Creating Security Alerts room..."
      room = Rooms::Open.create!(
        name: "Security Alerts",
        creator: User.first || User.create!(name: "System", email_address: "system@example.com")
      )
      puts "✅ Security Alerts room created with ID: #{room.id}"
    else
      puts "✅ Security Alerts room already exists with ID: #{room.id}"
    end
    
    # Create or find the security bot
    bot = User.find_by(email_address: "security-bot@system.local")
    
    if bot.nil?
      puts "Creating Security Bot..."
      bot = User.create!(
        name: "Security Bot",
        email_address: "security-bot@system.local",
        bot: true
      )
      puts "✅ Security Bot created with ID: #{bot.id}"
    else
      puts "✅ Security Bot already exists with ID: #{bot.id}"
    end
    
    # Add the bot to the security alerts room
    unless room.users.include?(bot)
      room.memberships.create!(user: bot, involvement: "everything")
      puts "✅ Security Bot added to Security Alerts room"
    end
    
    puts "\n🎉 Security Alerts setup complete!"
    puts "Room ID: #{room.id}"
    puts "Bot ID: #{bot.id}"
    puts "\nConfigure your ecommerce app with:"
    puts "CAMPFIRE_BASE_URL=http://localhost:3000"
    puts "CAMPFIRE_ROOM_ID=#{room.id}"
    puts "CAMPFIRE_BOT_KEY=#{bot.bot_key}" if bot.respond_to?(:bot_key)
  end
  
  desc "Test security alert"
  task test: :environment do
    puts "Sending test security alert..."
    
    room = Room.find_by(name: "Security Alerts")
    bot = User.find_by(email_address: "security-bot@system.local")
    
    if room && bot
      message = room.messages.create!(
        body: "🧪 **Test Security Alert**\nThis is a test message from the security alerts system.",
        creator: bot
      )
      message.broadcast_create
      puts "✅ Test alert sent successfully!"
    else
      puts "❌ Security alerts not set up. Run: rails security_alerts:setup"
    end
  end
end
