# E-Sika: Multi-selling E-commerce SaaS Platform

E-Sika is a sophisticated e-commerce SaaS platform with advanced UI/UX capabilities that support multiple selling models including physical products, digital downloads, services, and affiliate marketing.

## Features

- **Multi-tenancy**: Each account gets its own isolated storefront
- **Multiple selling models**: Support for physical products, digital products, services, and affiliate marketing
- **Advanced store customization**: Theme engine with visual editor for non-technical store owners
- **Comprehensive admin dashboard**: Manage products, orders, customers, and analytics
- **Secure payment processing**: Integration with multiple payment gateways
- **Responsive design**: Modern UI/UX with mobile-first approach

## Technical Architecture

- **Backend**: Ruby on Rails 8.0 with Domain-Driven Design approach
- **Database**: PostgreSQL for relational data with JSON capabilities
- **Frontend**: Hotwire (Turbo + Stimulus) with TailwindCSS
- **Caching**: Redis for caching and background jobs
- **Deployment**: Docker with Kamal for easy deployment

## Domain Models

The application is structured around the following bounded contexts:

1. **Account Management**: Multi-tenancy with isolated storefronts and team permissions (using acts_as_tenant)
2. **Product Management**: Physical products, digital products, dropshipping, and affiliate product tracking
3. **Store Operations**: Customizable storefronts, analytics, and payment processing
4. **Order Processing**: Unified checkout flow, order fulfillment, and return management

## Setup and Installation

### Prerequisites

- Ruby 3.3.0
- PostgreSQL 14+
- Node.js 16+
- Yarn 1.22+

### Development Setup

1. Clone the repository
   ```bash
   git clone https://github.com/yourusername/e-sika.git
   cd e-sika
   ```

2. Install dependencies
   ```bash
   bundle install
   yarn install
   ```

3. Setup the database
   ```bash
   bin/rails db:create db:migrate db:seed
   ```

4. Start the development server
   ```bash
   bin/dev
   ```

5. Visit http://localhost:3000 in your browser

### Docker Setup

1. Build the Docker image
   ```bash
   docker build -t e-sika .
   ```

2. Run the container
   ```bash
   docker run -p 3000:3000 -e RAILS_MASTER_KEY=$(cat config/master.key) e-sika
   ```

## Deployment

The application can be deployed using Kamal:

```bash
kamal setup
kamal deploy
```

## Testing

Run the test suite with:

```bash
bin/rails test
bin/rails test:system
```

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.
