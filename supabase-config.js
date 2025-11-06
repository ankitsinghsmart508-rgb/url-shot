// Supabase Configuration
const SUPABASE_URL = 'https://ngtvntaqcaxwwavwlewt.supabase.co';
const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5ndHZudGFxY2F4d3dhdndsZXd0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIyNzYxMjQsImV4cCI6MjA3Nzg1MjEyNH0.-kfRbcjqgXtJ3ZtI2rxin5szBgAxsA_Eq0Mnx3rhWMo';

// Load Supabase Client
const script = document.createElement('script');
script.src = 'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2';
script.onload = function() {
    // Initialize Supabase client
    if (window.supabase && window.supabase.createClient) {
        window.supabaseClient = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
        console.log('Supabase connected successfully!');
        
        // Initialize database operations
        window.SmartLinkDB = new SmartLinkDatabase();
    } else {
        console.error('Supabase library not loaded properly');
        // Disable database features gracefully
        window.SmartLinkDB = null;
    }
};
document.head.appendChild(script);

// Database Operations Class
class SmartLinkDatabase {
    constructor() {
        this.supabase = window.supabaseClient;
    }

    // Save shortened URL to database
    async saveUrl(urlData) {
        try {
            const { data, error } = await this.supabase
                .from('smartlink_urls')
                .insert([{
                    short_id: urlData.shortId,
                    original_url: urlData.originalUrl,
                    short_url: urlData.shortUrl,
                    click_count: 0,
                    created_at: new Date().toISOString(),
                    user_ip: await this.getUserIP(),
                    user_agent: navigator.userAgent
                }]);

            if (error) {
                console.error('Error saving URL:', error);
                return { success: false, error };
            }

            console.log('URL saved successfully:', data);
            return { success: true, data };
        } catch (error) {
            console.error('Database error:', error);
            return { success: false, error };
        }
    }

    // Get URL by short ID
    async getUrl(shortId) {
        try {
            const { data, error } = await this.supabase
                .from('smartlink_urls')
                .select('*')
                .eq('short_id', shortId)
                .single();

            if (error) {
                console.error('Error fetching URL:', error);
                return { success: false, error };
            }

            return { success: true, data };
        } catch (error) {
            console.error('Database error:', error);
            return { success: false, error };
        }
    }

    // Update click count
    async incrementClickCount(shortId) {
        try {
            const { data, error } = await this.supabase
                .rpc('increment_click_count', { 
                    url_short_id: shortId 
                });

            if (error) {
                console.error('Error updating click count:', error);
                return { success: false, error };
            }

            return { success: true, data };
        } catch (error) {
            console.error('Database error:', error);
            return { success: false, error };
        }
    }

    // Get all URLs for dashboard
    async getAllUrls(limit = 50) {
        try {
            const { data, error } = await this.supabase
                .from('smartlink_urls')
                .select('*')
                .order('created_at', { ascending: false })
                .limit(limit);

            if (error) {
                console.error('Error fetching URLs:', error);
                return { success: false, error };
            }

            return { success: true, data };
        } catch (error) {
            console.error('Database error:', error);
            return { success: false, error };
        }
    }

    // Get analytics data
    async getAnalytics(shortId) {
        try {
            const { data, error } = await this.supabase
                .from('smartlink_analytics')
                .select('*')
                .eq('short_id', shortId)
                .order('created_at', { ascending: false });

            if (error) {
                console.error('Error fetching analytics:', error);
                return { success: false, error };
            }

            return { success: true, data };
        } catch (error) {
            console.error('Database error:', error);
            return { success: false, error };
        }
    }

    // Log analytics event
    async logAnalytics(shortId, eventType, eventData = {}) {
        try {
            const { data, error } = await this.supabase
                .from('smartlink_analytics')
                .insert([{
                    short_id: shortId,
                    event_type: eventType,
                    event_data: eventData,
                    user_ip: await this.getUserIP(),
                    user_agent: navigator.userAgent,
                    referrer: document.referrer,
                    created_at: new Date().toISOString()
                }]);

            if (error) {
                console.error('Error logging analytics:', error);
                return { success: false, error };
            }

            return { success: true, data };
        } catch (error) {
            console.error('Database error:', error);
            return { success: false, error };
        }
    }

    // Get user IP address
    async getUserIP() {
        try {
            const response = await fetch('https://api.ipify.org?format=json');
            const data = await response.json();
            return data.ip;
        } catch (error) {
            console.error('Error getting IP:', error);
            return 'unknown';
        }
    }

    // Search URLs
    async searchUrls(query) {
        try {
            const { data, error } = await this.supabase
                .from('smartlink_urls')
                .select('*')
                .or(`original_url.ilike.%${query}%,short_id.ilike.%${query}%`)
                .order('created_at', { ascending: false });

            if (error) {
                console.error('Error searching URLs:', error);
                return { success: false, error };
            }

            return { success: true, data };
        } catch (error) {
            console.error('Database error:', error);
            return { success: false, error };
        }
    }

    // Delete URL
    async deleteUrl(shortId) {
        try {
            const { data, error } = await this.supabase
                .from('smartlink_urls')
                .delete()
                .eq('short_id', shortId);

            if (error) {
                console.error('Error deleting URL:', error);
                return { success: false, error };
            }

            return { success: true, data };
        } catch (error) {
            console.error('Database error:', error);
            return { success: false, error };
        }
    }
}
