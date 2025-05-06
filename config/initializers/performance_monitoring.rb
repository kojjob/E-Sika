# Performance monitoring configuration

# Log slow queries in development
if Rails.env.development?
  # Set a threshold for slow queries (in milliseconds)
  ActiveRecord::Base.logger.level = Logger::DEBUG
  
  # Log slow queries
  ActiveSupport::Notifications.subscribe('sql.active_record') do |*args|
    event = ActiveSupport::Notifications::Event.new(*args)
    
    # Skip SCHEMA queries
    next if event.payload[:name] == 'SCHEMA'
    
    # Log queries that take more than 100ms
    if event.duration > 100.0
      logger = Rails.logger
      logger.debug "SLOW QUERY (#{event.duration.round(1)}ms): #{event.payload[:sql]}"
    end
  end
end

# Monitor memory usage in development
if Rails.env.development?
  # Log memory usage after each request
  ActiveSupport::Notifications.subscribe('process_action.action_controller') do |*args|
    event = ActiveSupport::Notifications::Event.new(*args)
    
    # Get memory usage
    memory_usage = `ps -o rss= -p #{Process.pid}`.to_i / 1024
    
    # Log memory usage
    Rails.logger.debug "Memory Usage: #{memory_usage}MB"
  end
end

# Monitor view rendering time
ActiveSupport::Notifications.subscribe('render_template.action_view') do |*args|
  event = ActiveSupport::Notifications::Event.new(*args)
  
  # Log slow view renders in development
  if Rails.env.development? && event.duration > 200.0
    Rails.logger.debug "SLOW VIEW RENDER (#{event.duration.round(1)}ms): #{event.payload[:identifier]}"
  end
end
