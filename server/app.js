const http = require('http');
const express = require('express');
const path = require('path');
const { Server } = require("socket.io");

const app = express();
const server = http.createServer(app);
const io = new Server(server);

app.use(express.static(path.resolve('./public')));


/// Socket.io Handle

io.on('connection', (socket) => {
  console.log('a user connected', socket.id);
  socket.on('send_message', (message)=>{
    console.log(message);
    io.emit('send_message', message);
  });
});


app.get('/', (req, res) => {
    res.sendFile('/public/index.html');
})

server.listen(9000, () => {
    console.log('Server started');
})