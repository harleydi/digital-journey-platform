const express = require("express");
const cors = require("cors");
require("dotenv").config();

const app = express();
const PORT = 3000 || process.env.PORT;

// Middleware
app.use(
  cors({
    origin: process.env.DEVELOPMENT,
    credentials: true,
  }),
);
app.use(express.json());

// Test Routes
app.use("/api/test", require("./routes/test"));

// Routes
app.use("/api/auth", require("./routes/auth"));
// app.use('/api/classes', require('./routes/classes'))

// Start Server
app.listen(PORT, () => {
  console.log(`Server listening on port ${PORT}`);
});
