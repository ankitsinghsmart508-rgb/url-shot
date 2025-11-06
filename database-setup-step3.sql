-- STEP 3: Create Functions
-- Run this after Step 2 is successful

-- Function to increment click count
CREATE OR REPLACE FUNCTION increment_click_count(url_short_id VARCHAR)
RETURNS INTEGER AS $$
DECLARE
    new_count INTEGER;
BEGIN
    UPDATE smartlink_urls 
    SET click_count = click_count + 1, updated_at = NOW()
    WHERE short_id = url_short_id;
    
    SELECT click_count INTO new_count 
    FROM smartlink_urls 
    WHERE short_id = url_short_id;
    
    RETURN COALESCE(new_count, 0);
END;
$$ LANGUAGE plpgsql;

-- Function to get URL statistics
CREATE OR REPLACE FUNCTION get_url_stats(url_short_id VARCHAR)
RETURNS TABLE(
    total_clicks INTEGER,
    unique_clicks INTEGER,
    today_clicks INTEGER,
    week_clicks INTEGER,
    month_clicks INTEGER
) AS $$
BEGIN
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
END;
$$ LANGUAGE plpgsql;
