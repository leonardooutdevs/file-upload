# Swovo - Product CSV Importer

Full-stack application for uploading, processing, and storing CSV product data with multi-currency support.

## 🛠️ Requirements

![ruby](https://img.shields.io/badge/Ruby-3.2.2-e62b12?style=flat&logo=ruby&logoColor=e62b12)
![rails](https://img.shields.io/badge/Ruby_on_Rails-v8.0.4-e62b12?style=flat&logo=ruby-on-rails&logoColor=e62b12)
![postgre](https://img.shields.io/badge/PostgreSQL-v15-4169E1?style=flat&logo=PostgreSQL&logoColor=black)
![redis](https://img.shields.io/badge/Redis-latest-e62b12?&style=flat&logo=redis&logoColor=e62b12)

## 🚀 Quick Start

### 1. Environment Setup

Copy the sample environment file and configure it:

```bash
cp .env.sample .env
```

### 2. Build and Run

```bash
# Build the images
docker-compose build

# Start all services (PostgreSQL, Redis, Rails, Sidekiq)
docker-compose up
```

Or in a single command:

```bash
docker-compose up --build
```

### 3. Access the Application

- **Rails API**: http://localhost:3000
- **PostgreSQL**: localhost:5432
- **Redis**: localhost:6379

## 🐳 Docker Services

- **postgres**: PostgreSQL 15 database
- **redis**: Cache and queue backend for Sidekiq
- **swovo**: Main Rails application
- **sidekiq**: Background job processor for async tasks

## 🔧 Development Commands

Execute commands inside the container:

```bash
# Rails console
docker-compose exec swovo rails c

# Run migrations
docker-compose exec swovo rails db:migrate

# Run tests
docker-compose exec swovo rspec

# Run linters (RuboCop, Reek, Brakeman)
docker-compose exec swovo bin/qa

# Check test coverage
open coverage/index.html
```

## 📋 Available Commands

```bash
# Build and start all services
docker-compose up --build

# Start in detached mode
docker-compose up -d

# View logs
docker-compose logs -f swovo

# Stop all services
docker-compose down

# Clean volumes and rebuild
docker-compose down -v
docker-compose up --build
```

## 🧪 Testing

```bash
# Run all tests
docker-compose exec swovo rspec

# Run specific test file
docker-compose exec swovo rspec spec/models/product_spec.rb

# Run with coverage
docker-compose exec swovo rspec
open coverage/index.html
```

## 📊 Code Quality

```bash
# Run all linters
docker-compose exec swovo bin/qa

# Run individually
docker-compose exec swovo rubocop
docker-compose exec swovo reek
docker-compose exec swovo brakeman
```
