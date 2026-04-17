#!/bin/sh

# 1. Start the temporary internet-facing Ollama instance
echo "Starting emporary internet-facing Ollama instance..."
ollama serve > /dev/null 2>&1 &
PID=$!

# Wait until the Ollama API is responsive
until ollama list > /dev/null 2>&1; do
  sleep 1
done

# 2. Define the download logic with error handling
pull_model() {
  MODEL=$1
  # Check if model already exists exactly in the list
  if ollama list | awk '{print $1}' | grep -Eqx "${MODEL}|${MODEL}:latest"; then
    echo "✅ Model '$MODEL' already exists. Skipping."
  else
    echo "⬇️ Pulling '$MODEL' (this requires internet)..."
    if ollama pull "$MODEL"; then
      echo "✅ Successfully pulled '$MODEL'."
    else
      echo "❌ ERROR: Failed to pull '$MODEL'. Check the spelling and try again."
    fi
  fi
}

pull_model "nomic-embed-text"


# Step B: Process custom extra models
if [ -n "$EXTRA_MODELS" ]; then
  echo "--- Attempting to pull Extra Models ---"
  MODELS=$(echo "$EXTRA_MODELS" | tr ',' ' ')
  for M in $MODELS; do
    M=$(echo "$M" | awk '{$1=$1};1') # Trim whitespace
    if [ -n "$M" ]; then
      pull_model "$M"
    fi
  done
fi

# Extract the list, and use grep -v to REMOVE any line starting with "nomic-embed-text"
OTHER_MODELS=$(ollama list | tail -n +2 | awk '{print $1}' | grep -v "^nomic-embed-text")

# If the entire list of installed models is EXACTLY just "nomic-embed-text"
if [ -z "$OTHER_MODELS" ]; then
  echo "⚠️ WARNING: Only the base embedding model was found."
  echo "⚠️ This means no extra models were provided, or the downloads failed (e.g., due to a typo)."
  echo "--- Installing fallback chat model (llama3.2:1b) so the UI has a working brain! ---"
  pull_model "llama3.2:1b"
else
  echo "--- System check complete: $EXISTING_MODELS models are ready to go! ---"
fi

# 4. Cleanup
echo "Shutting down temporary server..."
kill $PID
wait $PID 2>/dev/null

echo "Download script finished successfully!"