const http = require('http');
const express = require('express');
const { Server } = require('socket.io');

const app = express();
const server = http.createServer(app);
const io = new Server(server);

// Map to track userId => socketId
const userSocketMap = new Map();

// Middleware
app.use(express.json());

// Socket.IO Connection Handler
io.on('connection', (socket) => {
  console.log(`[SOCKET] Connected: ${socket.id}`);

  // User joins a session
  socket.on('user-join', (userId) => {
    if (!userId) return;
    userSocketMap.set(userId, socket.id);
    console.log(`[SOCKET] User ${userId} joined with socket ${socket.id}`);
    io.to(socket.id).emit("Session join", "Your session has been started");
  });

  // Handle private message
  socket.on('private-message', ({ from, to, message }) => {
    const targetSocketId = userSocketMap.get(to);
    if (targetSocketId) {
      io.to(targetSocketId).emit('newMessage', { from, msg: message });
      console.log(`[MESSAGE] ${from} → ${to}: ${message}`);
    } else {
      console.log(`[MESSAGE] Failed: ${to} not connected`);
      // Optionally, notify sender user that recipient is not online
      io.to(socket.id).emit('user-offline', `User ${to} is not online`);
    }
  });

  // Handle disconnection
  socket.on('disconnect', () => {
    for (const [userId, socketId] of userSocketMap.entries()) {
      if (socketId === socket.id) {
        userSocketMap.delete(userId);
        console.log(`[SOCKET] Disconnected: ${socket.id} (User: ${userId})`);
        break;
      }
    }
  });
});




// Logout API (same as before)
app.get('/api/logout', (req, res) => {
  const userId = req.query.userId;

  if (!userId) {
    return res.status(400).json({
      success: false,
      message: "userId is required",
    });
  }

  const socketId = userSocketMap.get(userId);
  if (socketId) {
    io.to(socketId).emit("Session expired", "Your session has been expired");
    userSocketMap.delete(userId);
    console.log(`[API] Logout: ${userId} (Socket: ${socketId})`);
    return res.status(200).json({
      success: true,
      message: "Logout successful",
    });
  } else {
    return res.status(400).json({
      success: false,
      message: "No active session found for user",
    });
  }
});

// Start the server
const PORT = 9000;
server.listen(PORT, '0.0.0.0', () => {
  console.log(`[SERVER] Running on http://0.0.0.0:${PORT}`);
});
