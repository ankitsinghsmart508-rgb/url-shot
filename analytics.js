// Google Analytics Configuration
(function() {
    // Google Analytics Tracking ID (Replace with your actual tracking ID)
    const GA_TRACKING_ID = 'GA-XXXXXXXXX-X';
    
    // Load Google Analytics script
    const script = document.createElement('script');
    script.async = true;
    script.src = `https://www.googletagmanager.com/gtag/js?id=${GA_TRACKING_ID}`;
    document.head.appendChild(script);
    
    // Initialize Google Analytics
    window.dataLayer = window.dataLayer || [];
    function gtag(){dataLayer.push(arguments);}
    gtag('js', new Date());
    gtag('config', GA_TRACKING_ID, {
        page_title: document.title,
        page_location: window.location.href,
        send_page_view: true
    });
    
    // Track custom events
    window.trackEvent = function(action, category = 'General', label = '', value = 0) {
        gtag('event', action, {
            event_category: category,
            event_label: label,
            value: value
        });
    };
    
    // Track page views for SPA navigation
    window.trackPageView = function(pagePath, pageTitle) {
        gtag('config', GA_TRACKING_ID, {
            page_path: pagePath,
            page_title: pageTitle
        });
    };
    
    // Auto-track outbound links
    document.addEventListener('click', function(e) {
        if (e.target.tagName === 'A' && e.target.href) {
            const url = new URL(e.target.href);
            if (url.hostname !== window.location.hostname) {
                gtag('event', 'click', {
                    event_category: 'outbound',
                    event_label: url.href,
                    transport_type: 'beacon'
                });
            }
        }
    });
    
    // Track form submissions
    document.addEventListener('submit', function(e) {
        if (e.target.tagName === 'FORM') {
            gtag('event', 'form_submit', {
                event_category: 'engagement',
                event_label: e.target.id || 'unnamed_form'
            });
        }
    });
    
    // Track scroll depth
    let maxScroll = 0;
    window.addEventListener('scroll', function() {
        const scrollPercent = Math.round((window.scrollY / (document.body.scrollHeight - window.innerHeight)) * 100);
        if (scrollPercent > maxScroll && scrollPercent % 25 === 0) {
            maxScroll = scrollPercent;
            gtag('event', 'scroll', {
                event_category: 'engagement',
                event_label: `${scrollPercent}%`,
                value: scrollPercent
            });
        }
    });
    
    console.log('Google Analytics initialized with tracking ID:', GA_TRACKING_ID);
})();
