const jwt = require('jsonwebtoken')
const supabase = require('../services/supabase.js')


const verifyToken = async (req, res, next) => {
    try {
        const authHeader = req.headers.authorization

        if (!authHeader || !authHeader.startsWith('Bearer ')) {
            return res.status(401).json({
                success: false,
                message: 'No token provided'
            })
        }

        const token = authHeader.split(' ')[1]

        const decoded = jwt.verify(token, process.env.JWT_SECRET)

        // console.log(decoded)
        const { data: user, error } = await supabase
            .from('users')
            .select('*')
            .eq('id', decoded.userId)
            .single()

        if ( error || !user ) {
            res.status(401).json({ error: 'User not found!' })
        }

        if (!user.is_active) {
            res.status(403).json({ error: 'Account deactivated!' })
        }

        req.user = user

        next()

    } catch (error) {
        return res.status(401).json({
            success: false,
            message: 'Error',
            error: error.message
        })
    }
}


module.exports = { verifyToken }