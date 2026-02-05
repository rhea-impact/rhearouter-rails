# RheaRouter Rails Deployment Guide

Complete guide for deploying RheaRouter Rails on Ubuntu 24.04.

## Prerequisites

### System Requirements
- Ubuntu 24.04 LTS (or similar)
- 8GB+ RAM (32GB recommended)
- GPU with 8GB+ VRAM (for Ollama)
- Ruby 3.2.3
- Ollama installed and running

### Install Dependencies

```bash
# System packages
sudo apt update
sudo apt install -y \
  build-essential \
  libssl-dev \
  libyaml-dev \
  libreadline-dev \
  zlib1g-dev \
  libncurses5-dev \
  libffi-dev \
  libgdbm-dev \
  sqlite3 \
  libsqlite3-dev

# Ruby (if not installed)
# Option 1: Via rbenv (recommended)
git clone https://github.com/rbenv/rbenv.git ~/.rbenv
git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build
echo 'export PATH="$HOME/.rbenv/bin:$PATH"' >> ~/.bashrc
echo 'eval "$(rbenv init -)"' >> ~/.bashrc
source ~/.bashrc
rbenv install 3.2.3
rbenv global 3.2.3

# Option 2: Via system package
sudo apt install -y ruby-full

# Bundler
gem install bundler
```

## Installation

### 1. Clone Repository

```bash
cd /home/$USER/repos
git clone https://github.com/rhea-impact/rhearouter-rails.git
cd rhearouter-rails
```

### 2. Install Gems

```bash
bundle config set --local path 'vendor/bundle'
bundle install
```

If you encounter errors, ensure all dependencies are installed:
```bash
sudo apt install -y libyaml-dev libffi-dev
```

### 3. Configure Environment

```bash
# Copy environment template
cp .env.example .env

# Generate secret key
SECRET_KEY=$(bundle exec rails secret)

# Edit .env
nano .env
```

Required settings:
```bash
RAILS_ENV=production
PORT=3000
SECRET_KEY_BASE=<generated-secret>
API_KEYS=<your-comma-separated-keys>
OLLAMA_URL=http://localhost:11434
```

### 4. Setup Database

```bash
# Create and migrate database
RAILS_ENV=production bundle exec rails db:create
RAILS_ENV=production bundle exec rails db:migrate

# Verify
bundle exec rails db:migrate:status
```

### 5. Verify Installation

```bash
# Test server locally
bundle exec rails server

# In another terminal, test
curl http://localhost:3000/health
```

## Systemd Service

### Install Service

```bash
# Copy service file
sudo cp deployment/rhearouter-rails.service /etc/systemd/system/

# Reload systemd
sudo systemctl daemon-reload

# Enable service
sudo systemctl enable rhearouter-rails

# Start service
sudo systemctl start rhearouter-rails

# Check status
sudo systemctl status rhearouter-rails
```

### Service Management

```bash
# Start
sudo systemctl start rhearouter-rails

# Stop
sudo systemctl stop rhearouter-rails

# Restart
sudo systemctl restart rhearouter-rails

# View logs
sudo journalctl -u rhearouter-rails -f

# View recent logs
sudo journalctl -u rhearouter-rails -n 100
```

## Tailscale Integration

### Setup HTTPS Access

```bash
# Install Tailscale (if not already)
curl -fsSL https://tailscale.com/install.sh | sh

# Enable Tailscale Serve
tailscale serve --bg http://127.0.0.1:3000

# Check status
tailscale serve status

# Access via HTTPS
curl https://$(hostname).tail*.ts.net/health
```

### Firewall Rules

```bash
# Allow from Tailscale network
sudo ufw allow from 100.0.0.0/8 to any port 3000 comment 'RheaRouter Rails Tailscale'

# Check rules
sudo ufw status
```

## Production Checklist

### Pre-Deployment
- [ ] `.env` configured with production settings
- [ ] `SECRET_KEY_BASE` generated and set
- [ ] `API_KEYS` configured
- [ ] Database created and migrated
- [ ] Ollama running and accessible
- [ ] Required models pulled (`ollama pull llama3.1:8b`)

### Post-Deployment
- [ ] Service starts successfully
- [ ] Health checks pass (`/health/ready`)
- [ ] API authentication works
- [ ] Rate limiting functional
- [ ] Logs writing to journald
- [ ] Ollama connection successful
- [ ] HTTPS access via Tailscale (if applicable)

## Monitoring

### Health Checks

```bash
# Basic health
curl http://localhost:3000/health

# Readiness (checks DB + Ollama)
curl http://localhost:3000/health/ready

# System status
curl http://localhost:3000/status
```

### System Resources

```bash
# Service status
sudo systemctl status rhearouter-rails

# Logs
sudo journalctl -u rhearouter-rails -f

# CPU/Memory
htop

# GPU (VRAM)
watch -n 1 nvidia-smi

# Database size
ls -lh storage/production.sqlite3
```

### Analytics

```bash
# Rails console
RAILS_ENV=production bundle exec rails console

# Usage stats
Request.usage_stats(period: 7.days)

# Error rate
Request.error_rate(period: 1.hour)

# Recent requests
Request.recent.count
```

## Troubleshooting

### Service Won't Start

```bash
# Check logs
sudo journalctl -u rhearouter-rails -n 50

# Common issues:
# 1. Ollama not running
sudo systemctl status ollama

# 2. Port already in use
sudo lsof -i :3000

# 3. Database not created
RAILS_ENV=production bundle exec rails db:create db:migrate

# 4. Missing gems
bundle install
```

### Ollama Connection Failed

```bash
# Check Ollama is running
systemctl status ollama

# Test Ollama directly
curl http://localhost:11434/api/tags

# Restart Ollama
sudo systemctl restart ollama
```

### Database Issues

```bash
# Reset database (WARNING: deletes all data)
RAILS_ENV=production bundle exec rails db:drop db:create db:migrate

# Run migrations
RAILS_ENV=production bundle exec rails db:migrate

# Check migration status
RAILS_ENV=production bundle exec rails db:migrate:status
```

### Permission Errors

```bash
# Ensure correct ownership
sudo chown -R $USER:$USER /home/$USER/repos/rhearouter-rails

# Ensure storage directory exists
mkdir -p storage

# Ensure tmp directory exists
mkdir -p tmp/pids
```

## Updating

### Update Application

```bash
cd /home/$USER/repos/rhearouter-rails

# Pull latest changes
git pull origin main

# Install any new gems
bundle install

# Run migrations
RAILS_ENV=production bundle exec rails db:migrate

# Restart service
sudo systemctl restart rhearouter-rails

# Verify
sudo systemctl status rhearouter-rails
```

### Update Ruby

```bash
# Via rbenv
rbenv install 3.2.3
rbenv global 3.2.3

# Reinstall gems
bundle install

# Restart service
sudo systemctl restart rhearouter-rails
```

## Backup & Restore

### Backup

```bash
# Create backup directory
mkdir -p ~/backups/rhearouter-rails

# Backup database
cp storage/production.sqlite3 ~/backups/rhearouter-rails/db-$(date +%Y%m%d).sqlite3

# Backup environment
cp .env ~/backups/rhearouter-rails/env-$(date +%Y%m%d).bak

# Keep 30 days
find ~/backups/rhearouter-rails -name "*.sqlite3" -mtime +30 -delete
```

### Restore

```bash
# Stop service
sudo systemctl stop rhearouter-rails

# Restore database
cp ~/backups/rhearouter-rails/db-20260205.sqlite3 storage/production.sqlite3

# Restore environment
cp ~/backups/rhearouter-rails/env-20260205.bak .env

# Start service
sudo systemctl start rhearouter-rails
```

## Security

### API Keys

```bash
# Generate secure key
openssl rand -hex 32

# Add to .env
echo "API_KEYS=key1,key2,key3" >> .env

# Restart service
sudo systemctl restart rhearouter-rails
```

### Network Security

```bash
# Restrict to Tailscale only
sudo ufw delete allow 3000
sudo ufw allow from 100.0.0.0/8 to any port 3000
```

### Logs

```bash
# Rotate logs
sudo journalctl --vacuum-time=7d

# Limit journal size
sudo journalctl --vacuum-size=500M
```

## Performance Tuning

### Puma Configuration

Edit `config/puma.rb`:

```ruby
# Workers (1 for VRAM constraint)
workers 1

# Threads (adjust based on load)
threads 2, 5
```

### Database Optimization

```bash
# Vacuum database
RAILS_ENV=production bundle exec rails db:migrate

# Or via SQLite
sqlite3 storage/production.sqlite3 "VACUUM;"
```

### VRAM Slots

Edit `.env`:

```bash
# Increase text slots if no vision models
VISION_SLOTS=0
TEXT_SLOTS=3
```

## Related Documentation

- [README.md](README.md) - Project overview
- [Python version](https://github.com/rhea-impact/rhearouter) - Original implementation
- [Ollama documentation](https://ollama.com/docs)
- [Rails guides](https://guides.rubyonrails.org/)
