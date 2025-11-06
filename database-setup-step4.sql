-- STEP 4: Create Policies and Views
-- Run this after Step 3 is successful

-- Enable Row Level Security
ALTER TABLE smartlink_urls ENABLE ROW LEVEL SECURITY;
ALTER TABLE smartlink_analytics ENABLE ROW LEVEL SECURITY;
ALTER TABLE smartlink_clicks ENABLE ROW LEVEL SECURITY;
ALTER TABLE smartlink_security_logs ENABLE ROW LEVEL SECURITY;

-- Create policies for anonymous access
CREATE POLICY "Allow anonymous access to smartlink_urls" ON smartlink_urls
    FOR ALL USING (true);

CREATE POLICY "Allow anonymous access to smartlink_analytics" ON smartlink_analytics
    FOR ALL USING (true);

CREATE POLICY "Allow anonymous access to smartlink_clicks" ON smartlink_clicks
    FOR ALL USING (true);

CREATE POLICY "Allow anonymous access to smartlink_security_logs" ON smartlink_security_logs
    FOR ALL USING (true);

-- Create dashboard statistics view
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
