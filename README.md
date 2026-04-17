# Local AI (quick guide)

[Complete guide and explaination] 

## Tools required
1. Docker https://docs.docker.com/get-started/get-docker/
2. VScode https://code.visualstudio.com/download
3. Continue [VScode plugin] https://marketplace.visualstudio.com/items?itemName=Continue.continue

## Steps to start

### Clone this project
```bash
git clone https://github.com/karanchuri/local-llm.git
```

### Run basic model ()
```bash
docker compose up -d
```

### [Advance] Override default model
For example if we want qwen2.5-coder:7b
```bash
EXTRA_MODELS="qwen2.5-coder:7b" docker compose up -d
```

## Change model

### Download model (comma seperated supported)
```bash
docker compose run --rm -e EXTRA_MODELS="deepseek-coder:1.3b,qwen2.5-coder:5b" downloader
```

### Change the config of "cotinue" plugin.
example
```bash
- model: qwen2.5-coder:7b
+ model: deepseek-coder:1.3b
```

Supported models --> https://ollama.com/library
