# Security Alerts Integration Setup

This document explains how to set up security alerts from your ecommerce application to be pushed to Campfire.

## Overview

The integration allows your ecommerce app to send Rack::Attack security notifications directly to a dedicated room in Campfire, providing real-time visibility into security events.

## Setup Steps

### 1. Set up Campfire (Security Alerts Room)

Run the setup task to create the necessary room and bot:

```bash
cd /Users/phanindra/Documents/dhh/once-campfire
rails security_alerts:setup
```

This will:
- Create a "Security Alerts" room
- Create a "Security Bot" user
- Add the bot to the room
- Display the room ID and bot information

### 2. Configure Your Ecommerce App

In your ecommerce app, set these environment variables:

```bash
# In your ecommerce app's .env file
CAMPFIRE_BASE_URL=http://localhost:3000  # or your Campfire URL
CAMPFIRE_ROOM_ID=1                       # The room ID from setup
CAMPFIRE_BOT_KEY=your_bot_key_here       # The bot key from setup
ENABLE_CAMPFIRE_NOTIFICATIONS=true      # Enable notifications
```

### 3. Install Dependencies

In your ecommerce app, add Faraday and related gems to your Gemfile:

```ruby
gem "faraday"
gem "faraday-retry"
gem "net-http-persistent"
```

Then run:
```bash
bundle install
```

### 4. Test the Integration

Test the security alerts:

```bash
# In Campfire
rails security_alerts:test

# In your ecommerce app, test the Faraday integration
rails campfire:test
rails campfire:test_connection

# You can also test by triggering a rate limit
# or by manually calling the service
```

## How It Works

1. **Rack::Attack Events**: When Rack::Attack blocks or throttles requests in your ecommerce app, it triggers notifications
2. **CampfireNotificationService**: Sends formatted security alerts to Campfire via HTTP
3. **Security Alerts Room**: Receives and displays the alerts in real-time
4. **Real-time Updates**: Uses Campfire's existing Turbo Streams for live updates

## Message Format

Security alerts are formatted with:
- 🚨 for errors (blocked IPs)
- ⚠️ for warnings (rate limits)
- ℹ️ for info messages

Each alert includes:
- IP address
- Request path
- Matched rule
- Timestamp
- Severity level

## Configuration Options

### Ecommerce App Configuration

Edit `config/campfire.yml`:

```yaml
default: &default
  base_url: <%= ENV.fetch('CAMPFIRE_BASE_URL', 'http://localhost:3000') %>
  room_id: <%= ENV.fetch('CAMPFIRE_ROOM_ID', '1') %>
  bot_key: <%= ENV.fetch('CAMPFIRE_BOT_KEY', 'your_bot_key_here') %>
  enabled: <%= ENV.fetch('ENABLE_CAMPFIRE_NOTIFICATIONS', 'false') == 'true' %>
  
  # HTTP timeout in seconds (default: 5)
  timeout: <%= ENV.fetch('CAMPFIRE_TIMEOUT', '5').to_i %>
  
  # Maximum number of retries for failed requests (default: 2)
  max_retries: <%= ENV.fetch('CAMPFIRE_MAX_RETRIES', '2').to_i %>
  
  # Faraday-specific settings
  pool_size: <%= ENV.fetch('CAMPFIRE_POOL_SIZE', '5').to_i %>
  keep_alive_timeout: <%= ENV.fetch('CAMPFIRE_KEEP_ALIVE_TIMEOUT', '30').to_i %>

development:
  <<: *default
  enabled: false  # Disable in development

production:
  <<: *default
  enabled: true   # Enable in production
```

### Faraday Features

The integration now uses Faraday with these advanced features:

- **Automatic Retries**: Exponential backoff for failed requests
- **Connection Pooling**: Reuses HTTP connections for better performance
- **Timeout Handling**: Configurable timeouts for different scenarios
- **JSON Middleware**: Automatic JSON serialization/deserialization
- **Logging**: Detailed request/response logging in development
- **Error Handling**: Comprehensive error handling and reporting

### Campfire Configuration

The security alerts room is automatically created and configured. You can:

- Add more users to the Security Alerts room
- Customize the bot's permissions
- Modify the message format in `SecurityAlertsController`

## Troubleshooting

### Common Issues

1. **Room not found**: Run `rails security_alerts:setup`
2. **Bot key missing**: Check that the bot was created and has a key
3. **Connection refused**: Verify CAMPFIRE_BASE_URL is correct
4. **Notifications not sending**: Check ENABLE_CAMPFIRE_NOTIFICATIONS is true

### Debugging

Enable debug logging in your ecommerce app:

```ruby
# In config/environments/development.rb
config.log_level = :debug
```

Check the logs for:
- HTTP request/response details
- Configuration loading
- Error messages

## Security Considerations

- The security alerts endpoint allows unauthenticated access
- Consider adding IP whitelisting for production
- Monitor the security alerts room for unusual activity
- Regularly rotate bot keys if they're compromised

## Customization

### Custom Message Format

Edit `SecurityAlertsController#build_security_alert_message` to customize the alert format.

### Additional Alert Types

Add new alert types in your ecommerce app's Rack::Attack configuration:

```ruby
# In your ecommerce app's rack_attack.rb
when :custom_alert
  CampfireNotificationService.send_security_alert(
    alert_type: 'custom_alert',
    ip_address: request.ip,
    path: request.path,
    rule: matched,
    severity: 'info'
  )
```

### Room Permissions

By default, the Security Bot has "everything" involvement. You can change this in the setup task or manually in the Campfire interface.
