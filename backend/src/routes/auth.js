const express = require("express");
const router = express.Router();
const supabase = require("../services/supabase.js");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const { verifyToken } = require("../middleware/auth.js");


// REGISTER

router.post("/register", async (req, res) => {
  try {
    const { email, fullName, password } = req.body;

    if (!email || !fullName || !password) {
      return res.json({
        success: false,
        message: "Missing inputs!",
      });
    }

    const { data: existingUser, error } = await supabase
      .from('users')
      .select('id')
      .eq('email', email)
      .single()

    if (existingUser) {
      return res.status(409).json({
        success: false,
        message: 'Email already registered!'
      })
    }

    const passwordHash = await bcrypt.hash(password, 10);

    const { data: newUser } = await supabase
      .from("users")
      .insert({
        email,
        password: passwordHash,
        full_name: fullName,
        role: 'participant'
      })
      .select();

    if (error) {
      return res.status(400).json({
        success: false,
        message: error.message,
      });
    }

    const token = jwt.sign(
      { userId: newUser.id, email: newUser.email }, 
      process.env.JWT_SECRET, 
      { expiresIn: process.env.JWT_EXPIRES_IN}
    );

    return res.status(201).json({
      success: true,
      message: "New Account Created!",
      token: token,
      user: {
        id: newUser.id,
        email: newUser.email,
        fullName: newUser.full_name,
        role: newUser.role
      },
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Server Error",
      error: error.message
    });
  }
});


// LOGIN

router.post('/login', async (req, res, next) => {
  try {
    const { email, password } = req.body

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email and password are required!'
      })
    }
    
    const { data: user, error } = await supabase
      .from('users')
      .select('*')
      .eq('email', email)
      .single()
    
    if (error) {
      return res.status(400).json({
        success: false,
        message: error.message
      })
    }
    
    const compare = await bcrypt.compare(password, user.password)
    if (!compare) {
      res.status(400).json({
        success: false,
        message: 'Password Incorrect'
      })
    }

    const token = jwt.sign(
      { userId: user.id, email: user.email}, 
      process.env.JWT_SECRET, 
      { expiresIn: process.env.JWT_EXPIRES_IN }
    )

    return res.status(201).json({
      success: true,
      message: 'Successfully Logged in!',
      token: token,
      user: user.email
    })

  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Server Error',
      error: error.message
    })
  }
})

router.get('/me', verifyToken, (req, res) => {
  res.json({
    success: true,
    user: req.user
  })
})

module.exports = router;
