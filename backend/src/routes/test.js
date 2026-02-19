const express = require('express')
const router = express.Router()
const supabase = require('../services/supabase')


router.get('/', async (req, res) => {
    try {
        const { data, error } = await supabase
            .from('classes')
            .select('*')
            .limit(5)

        if (error) {
            return res.status(400).json({ 
                success: false,
                message: 'Database Connection Failed',
                error: error.message
            })
        }

        res.json({
            success: true,
            message: 'Database Connection Successful!',
            users: data
        })
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Server Error',
            error: error.message
        })
    }
})


module.exports = router