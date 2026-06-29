// Import the core Node.js path module for working with directory routes
const path = require('path');
// Load environment variables from the parent directory's .env file
require('dotenv').config({ path: path.resolve(__dirname, '../.env') });

// Import the Node.js native HTTP server module
const http = require('http');
// Import the ws library for WebSocket real-time connection support
const WebSocket = require('ws');
// Import the configured Express app module containing API routes
const app = require('./src/app');
// Import the database coordinator module to test connections & initialize tables
const { initializeDatabase } = require('./database/db.js');
// Import the real-time mock data generator service
const { startGenerator } = require('./src/services/generator.js');

// Set the port from environment variables, defaulting to 5000 if not configured
const PORT = process.env.PORT || 5000;

// Immediate invoked async function expression to orchestrate backend bootup
(async () => {
  try {
    // 1. Initialize the SQLite/PostgreSQL tables and run the base database seeders
    await initializeDatabase(false);

    // 2. Wrap the Express request handler app inside a native Node HTTP server
    const server = http.createServer(app);

    // 3. Mount the WebSocket Server on top of the same HTTP port (sharing resources)
    const wss = new WebSocket.Server({ server });

    // Listen for incoming WebSocket connections from client browsers
    wss.on('connection', (ws) => {
      console.log('[WEBSOCKET] Client connected 📡');
      // Send a welcome payload to the client upon connection success
      ws.send(JSON.stringify({ type: 'WELCOME', message: 'Connected to live AMC Transaction Analytics Stream.' }));
      
      // Listen for client disconnection events (page close/refresh)
      ws.on('close', () => {
        console.log('[WEBSOCKET] Client disconnected 🔌');
      });
    });

    // 4. Launch the live transactional simulation rules engine if database seeding is active
    if (process.env.SEED_DATABASE === 'true') {
      startGenerator(wss);
    } else {
      console.log('[GENERATOR] Seeding is disabled; skipping real-time mock transaction simulation.');
    }

    // 5. Start listening for incoming HTTP and WebSocket packets
    server.listen(PORT, () => {
      console.log('====================================================');
      console.log(`⚡ Aegis Zero-Admin HTTP & WS Backend running on Port: ${PORT}`);
      console.log('====================================================');
    });
  } catch (err) {
    // Exit server process immediately with failure code if database fails to connect
    console.error('Failed to boot server due to database initialization error:', err.message);
    process.exit(1);
  }
})();
