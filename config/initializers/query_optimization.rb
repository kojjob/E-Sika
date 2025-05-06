# Database query optimization settings

# Increase the connection pool size for better performance under load
Rails.application.config.after_initialize do
  ActiveRecord::Base.connection_pool.disconnect!
  
  # Adjust pool size based on Puma/Unicorn workers and threads
  pool_size = ENV.fetch("RAILS_MAX_THREADS", 5).to_i
  
  # If using Puma in clustered mode, multiply by worker count
  if ENV["WEB_CONCURRENCY"]
    pool_size *= ENV.fetch("WEB_CONCURRENCY", 2).to_i
  end
  
  # Add some headroom
  pool_size += 5
  
  # Configure the connection pool
  ActiveRecord::Base.establish_connection(
    Rails.application.config.database_configuration[Rails.env].merge(
      "pool" => pool_size
    )
  )
  
  # Log the new pool size
  Rails.logger.info "Database connection pool size set to #{pool_size}"
end

# Enable query cache in production for better performance
if Rails.env.production?
  ActiveRecord::Base.connection.enable_query_cache!
end

# Set statement timeout to prevent long-running queries
ActiveRecord::Base.connection.execute("SET statement_timeout = 5000") if Rails.env.production?
