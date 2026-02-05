# RheaRouter Rails

**Ruby on Rails implementation of RheaRouter inference server**

Production-grade self-hosted inference gateway with OpenAI-compatible API.

> Sister project of [rhearouter](https://github.com/rhea-impact/rhearouter) (Python/FastAPI)

## Status

🚧 **In Development** - Rails port of the Python/FastAPI version

## Why Rails?

- Mature ecosystem with battle-tested conventions
- Built-in background jobs (ActiveJob)  
- Native WebSocket support (ActionCable)
- Powerful ORM (ActiveRecord)
- Interactive console for debugging
- Less boilerplate code

## Quick Start

```bash
# Clone and setup
git clone https://github.com/rhea-impact/rhearouter-rails.git
cd rhearouter-rails
bundle install
rails db:create db:migrate

# Start server
rails server

# Test
curl http://localhost:3000/health
```

## Architecture

The Rails version mirrors the Python implementation but uses Rails conventions:

- **Controllers** → `app/controllers/v1/chat_controller.rb`
- **Services** → `app/services/ollama_service.rb`
- **Middleware** → `app/middleware/vram_flow_valve.rb`
- **Models** → `app/models/request.rb` (for logging)

## Roadmap

- [ ] Core API endpoints
- [ ] Rate limiting (Rack::Attack)
- [ ] VRAM flow valve
- [ ] Model routing
- [ ] Request logging
- [ ] Admin dashboard (Rails Admin)

## Related

- [RheaRouter Python](https://github.com/rhea-impact/rhearouter) - Original implementation
- [Ollama](https://ollama.com) - LLM backend

## License

MIT License - Copyright (c) 2026 Rhea Impact
