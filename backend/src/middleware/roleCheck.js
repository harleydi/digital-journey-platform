const supabase = require('../services/supabase.js')


const requireAdmin = async (req, res) => {
    try {
        if (!req.user) {
            return res.status(400).json({
                success: false,
                message: 'User does not exist'
            })
        }

        if (req.user.role !== 'admin') {
            return res.status(403).json({
                success: false,
                message: 'Access Denied. Admin only!',
                error: error.message
            })
        }

        return next()

    } catch (error) {
        return res.status(403).json({
            success: false,
            message: 'Server Error',
            error: error.message
        })
    }
}


const requireStaff = async (req, res) => {
    try {
        if (!req.user) {
            return res.status(400).json({
                success: false,
                message: 'User does not exist'
            })
        }

        if (req.user.role !== 'staff') {
            return res.status(403).json({
                success: false,
                message: 'Access Denied. Staff only!',
                error: error.message
            })
        }

        return next()

    } catch (error) {
        return res.status(403).json({
            success: false,
            message: 'Server Error',
            error: error.message
        })
    }
}


const requireParticipant = async (req, res) => {
    try {
        if (!req.user) {
            return res.status(400).json({
                success: false,
                message: 'User does not exist'
            })
        }

        if (req.user.role !== 'participant') {
            return res.status(403).json({
                success: false,
                message: 'Access Denied. Participant only!',
                error: error.message
            })
        }

        return next()

    } catch (error) {
        return res.status(403).json({
            success: false,
            message: 'Server Error',
            error: error.message
        })
    }
}


module.exports = { requireAdmin, requireStaff, requireParticipant }