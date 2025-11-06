-- STEP 2: Create Indexes and Foreign Keys
-- Run this after Step 1 is successful

-- Add foreign key constraints
ALTER TABLE smartlink_analytics 
ADD CONSTRAINT fk_analytics_short_id 
FOREIGN KEY (short_id) REFERENCES smartlink_urls(short_id) ON DELETE CASCADE;

ALTER TABLE smartlink_clicks 
ADD CONSTRAINT fk_clicks_short_id 
FOREIGN KEY (short_id) REFERENCES smartlink_urls(short_id) ON DELETE CASCADE;

-- Create indexes for better performance
CREATE INDEX idx_smartlink_urls_short_id ON smartlink_urls(short_id);
CREATE INDEX idx_smartlink_urls_created_at ON smartlink_urls(created_at DESC);
CREATE INDEX idx_smartlink_analytics_short_id ON smartlink_analytics(short_id);
CREATE INDEX idx_smartlink_analytics_created_at ON smartlink_analytics(created_at DESC);
CREATE INDEX idx_smartlink_clicks_short_id ON smartlink_clicks(short_id);
CREATE INDEX idx_smartlink_clicks_clicked_at ON smartlink_clicks(clicked_at DESC);
