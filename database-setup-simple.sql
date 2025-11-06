-- SmartLink Database Setup - Step by Step
-- Run each section separately in Supabase SQL Editor

-- STEP 1: Create Tables
-- Run this first

-- 1. Create smartlink_urls table
CREATE TABLE smartlink_urls (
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
CREATE TABLE smartlink_analytics (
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
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. Create smartlink_clicks table
CREATE TABLE smartlink_clicks (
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
    step_completed INTEGER DEFAULT 0
);

-- 4. Create smartlink_security_logs table
CREATE TABLE smartlink_security_logs (
    id BIGSERIAL PRIMARY KEY,
    short_id VARCHAR(10),
    event_type VARCHAR(50) NOT NULL,
    user_ip INET,
    user_agent TEXT,
    blocked BOOLEAN DEFAULT FALSE,
    reason TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
