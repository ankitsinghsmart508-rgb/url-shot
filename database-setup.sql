-- SmartLink Database Setup for Supabase
-- Run these SQL commands in your Supabase SQL Editor

-- 1. Create smartlink_urls table
CREATE TABLE IF NOT EXISTS smartlink_urls (
    id BIGSERIAL PRIMARY KEY,
    short_id VARCHAR(10) UNIQUE NOT NULL,
    original_url TEXT NOT NULL,
    short_url VARCHAR(255) NOT NULL,
    click_count INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    user_ip INET,
    user_agent TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    expires_at TIMESTAMP WITH TIME ZONE,
    password_hash VARCHAR(255),
    description TEXT,
    tags TEXT[]
);

-- 2. Create smartlink_analytics table
CREATE TABLE IF NOT EXISTS smartlink_analytics (
    id BIGSERIAL PRIMARY KEY,
    short_id VARCHAR(10) NOT NULL,
    event_type VARCHAR(50) NOT NULL,
    event_data JSONB,
    user_ip INET,
    user_agent TEXT,
    referrer TEXT,
    country VARCHAR(2),
    city VARCHAR(100),
    device_type VARCHAR(50),
    browser VARCHAR(50),
    os VARCHAR(50),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    FOREIGN KEY (short_id) REFERENCES smartlink_urls(short_id) ON DELETE CASCADE
);

-- 3. Create smartlink_clicks table for detailed click tracking
CREATE TABLE IF NOT EXISTS smartlink_clicks (
    id BIGSERIAL PRIMARY KEY,
    short_id VARCHAR(10) NOT NULL,
    clicked_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    user_ip INET,
    user_agent TEXT,
    referrer TEXT,
    country VARCHAR(2),
    city VARCHAR(100),
    device_type VARCHAR(50),
    browser VARCHAR(50),
    os VARCHAR(50),
    step_completed INTEGER DEFAULT 0, -- 0=started, 1=step1, 2=step2, 3=completed
    FOREIGN KEY (short_id) REFERENCES smartlink_urls(short_id) ON DELETE CASCADE
);

-- 4. Create smartlink_security_logs table
CREATE TABLE IF NOT EXISTS smartlink_security_logs (
    id BIGSERIAL PRIMARY KEY,
    short_id VARCHAR(10),
    event_type VARCHAR(50) NOT NULL, -- 'vpn_detected', 'adblocker_detected', 'suspicious_activity'
    user_ip INET,
    user_agent TEXT,
    blocked BOOLEAN DEFAULT FALSE,
    reason TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 5. Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_smartlink_urls_short_id ON smartlink_urls(short_id);
CREATE INDEX IF NOT EXISTS idx_smartlink_urls_created_at ON smartlink_urls(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_smartlink_analytics_short_id ON smartlink_analytics(short_id);
CREATE INDEX IF NOT EXISTS idx_smartlink_analytics_created_at ON smartlink_analytics(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_smartlink_clicks_short_id ON smartlink_clicks(short_id);
CREATE INDEX IF NOT EXISTS idx_smartlink_clicks_clicked_at ON smartlink_clicks(clicked_at DESC);

-- 6. Create function to increment click count (after tables are created)
CREATE OR REPLACE FUNCTION increment_click_count(url_short_id VARCHAR)
RETURNS INTEGER AS $$
DECLARE
    new_count INTEGER;
BEGIN
    -- Check if table exists first
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'smartlink_urls') THEN
        UPDATE smartlink_urls 
        SET click_count = click_count + 1, updated_at = NOW()
        WHERE short_id = url_short_id;
        
        SELECT click_count INTO new_count 
        FROM smartlink_urls 
        WHERE short_id = url_short_id;
        
        RETURN COALESCE(new_count, 0);
    ELSE
        RETURN 0;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- 7. Create function to get URL statistics
CREATE OR REPLACE FUNCTION get_url_stats(url_short_id VARCHAR)
RETURNS TABLE(
    total_clicks INTEGER,
    unique_clicks INTEGER,
    today_clicks INTEGER,
    week_clicks INTEGER,
    month_clicks INTEGER
) AS $$
BEGIN
    -- Check if tables exist first
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'smartlink_urls') AND
       EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'smartlink_clicks') THEN
        RETURN QUERY
        SELECT 
            COALESCE(u.click_count, 0) as total_clicks,
            COALESCE(COUNT(DISTINCT c.user_ip), 0)::INTEGER as unique_clicks,
            COALESCE(COUNT(CASE WHEN c.clicked_at >= CURRENT_DATE THEN 1 END), 0)::INTEGER as today_clicks,
            COALESCE(COUNT(CASE WHEN c.clicked_at >= CURRENT_DATE - INTERVAL '7 days' THEN 1 END), 0)::INTEGER as week_clicks,
            COALESCE(COUNT(CASE WHEN c.clicked_at >= CURRENT_DATE - INTERVAL '30 days' THEN 1 END), 0)::INTEGER as month_clicks
        FROM smartlink_urls u
        LEFT JOIN smartlink_clicks c ON u.short_id = c.short_id
        WHERE u.short_id = url_short_id
        GROUP BY u.click_count;
    ELSE
        -- Return default values if tables don't exist
        RETURN QUERY SELECT 0, 0, 0, 0, 0;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- 8. Create function to clean old analytics data (optional)
CREATE OR REPLACE FUNCTION cleanup_old_analytics()
RETURNS INTEGER AS $$
DECLARE
    deleted_count INTEGER := 0;
BEGIN
    -- Check if table exists first
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'smartlink_analytics') THEN
        DELETE FROM smartlink_analytics 
        WHERE created_at < NOW() - INTERVAL '90 days';
        
        GET DIAGNOSTICS deleted_count = ROW_COUNT;
    END IF;
    
    RETURN deleted_count;
END;
$$ LANGUAGE plpgsql;

-- 9. Create Row Level Security (RLS) policies
ALTER TABLE smartlink_urls ENABLE ROW LEVEL SECURITY;
ALTER TABLE smartlink_analytics ENABLE ROW LEVEL SECURITY;
ALTER TABLE smartlink_clicks ENABLE ROW LEVEL SECURITY;
ALTER TABLE smartlink_security_logs ENABLE ROW LEVEL SECURITY;

-- Allow anonymous users to read and insert (for public URL shortener)
CREATE POLICY "Allow anonymous access to smartlink_urls" ON smartlink_urls
    FOR ALL USING (true);

CREATE POLICY "Allow anonymous access to smartlink_analytics" ON smartlink_analytics
    FOR ALL USING (true);

CREATE POLICY "Allow anonymous access to smartlink_clicks" ON smartlink_clicks
    FOR ALL USING (true);

CREATE POLICY "Allow anonymous access to smartlink_security_logs" ON smartlink_security_logs
    FOR ALL USING (true);

-- 10. Create a view for dashboard statistics
CREATE OR REPLACE VIEW smartlink_dashboard_stats AS
SELECT 
    COUNT(*) as total_urls,
    SUM(click_count) as total_clicks,
    COUNT(CASE WHEN created_at >= CURRENT_DATE THEN 1 END) as urls_today,
    COUNT(CASE WHEN created_at >= CURRENT_DATE - INTERVAL '7 days' THEN 1 END) as urls_this_week,
    COUNT(CASE WHEN created_at >= CURRENT_DATE - INTERVAL '30 days' THEN 1 END) as urls_this_month,
    AVG(click_count) as avg_clicks_per_url
FROM smartlink_urls
WHERE is_active = true;

-- 11. Insert some sample data (optional - remove in production)
-- INSERT INTO smartlink_urls (short_id, original_url, short_url, click_count) VALUES
-- ('ABC123', 'https://www.google.com', 'https://smartlink.com/u/ABC123', 0),
-- ('XYZ789', 'https://www.github.com', 'https://smartlink.com/u/XYZ789', 0);

-- Success message
SELECT 'SmartLink database setup completed successfully!' as message;
