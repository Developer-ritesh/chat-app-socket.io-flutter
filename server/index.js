import express from "express";
import { Server } from "socket.io";
import cors from "cors";
import { createServer } from "http";
import jwt from "jsonwebtoken";


const port = 3001;
const jwtsecret = 'jwtsecret';

const app = express();
const server = new createServer(app);
const io = new Server(server, {
    cors: {
        origin: "*",
        methods: ["GET", "POST", "DELETE"],
        credentials: true,
    }
});


app.use(cors({
    cors: {
        origin: "*",
        methods: ["GET", "POST", "DELETE"],
        credentials: true,
    }
}));

app.get('/', (req, res)=> {
    res.send("Hello Socket");
});
app.get('/login', (req, res)=> {
    const token = jwt.sign({id: "asdfdskfjs"}, jwtsecret);
    res.send({
        token,
        msg: "Login Success",
    });
});

//socket middleware
io.use((socket, next) => {
    const token = socket.handshake.auth?.token;
    if (!token) {
        return next(new Error('Authentication error: Token missing'));
    }
    try {
    const decoded = jwt.verify(token, jwtsecret);
    if (!decoded['id']) {
        next(new Error('Token expired'));
    }
    next();
  } catch (error) {
    console.error(error.name);
    if (error.name === 'JsonWebTokenError') {
      next(new Error('Authentication error: Token expired'));
    } else {
      next(new Error('Authentication error: Invalid token'));
    }
  }
})

// socket
io.on("connection", (socket) => {
    console.log(`Socket connected : ${socket.id}`);
    socket.emit("welcome", {
        msg: `Welcome to postork server ${socket.id}`,
        socketId: socket.id,
    });
    socket.broadcast.emit("welcome", `${socket.id}  join the server`);

    /// on user disconnect
    socket.on('disconnect', (reason) => {
        console.log(`User disconnected: ${socket.id}, Reason: ${reason}`);
    });


    // To join Group
    socket.on('join-group', (data)=>{
        console.log(`Join group : ${data}`);
        socket.join(data);
    });


    /// for message event
    socket.on("message", (data)=> {
        console.log(`Message from ${socket.id}: ${data['msg']}`);

        // Option 1: Send to everyone except sender
        // socket.broadcast.emit("recive-message", data);

        // Option 2: To send to everyone including sender
        // io.emit("recive-message", data);

        // Option 3: To specific room { socket || io -> both work}
        // io.to(data['otherRoomId']).emit("recive-message", {
        //     msg: data['msg'],
        // });

        // Option 4: To Send Group via group name
        socket.to(data['room']).emit("recive-message", data);
    })
});




server.listen(port, '0.0.0.0', ()=> {
    console.log('Server running');
})