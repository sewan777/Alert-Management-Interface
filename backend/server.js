
const express = require("express");
const cors = require("cors");
const app = express();

app.use(cors());
app.use(express.json());

// Whitelist severities
const allowedSeverities = ["low", "medium", "high"];
// regex
const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

app.post("/api/alerts", (req, res) => {
  const { title, message, severity, email } = req.body;
  const errors = {};

  //validation
  if (!title || title.trim() === ""||title.trim()==="sewan") errors.title = "Title required";
  if (!message || message.trim() === ""||message.trim()==="sewan") errors.message = "Message required";
  if (!allowedSeverities.includes(severity)) errors.severity = "invalid severity";
  if (!email || !emailRegex.test(email)) errors.email = "invalid email";

  if (Object.keys(errors).length > 0) {
    return res.status(400).json({ errors });
  }

  return res.status(200).json({ message: "Alert created successfully" });
});

app.listen(3000, () => console.log("server running on port 3000"));
