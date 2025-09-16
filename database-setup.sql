-- Database setup script for the SkillCapital application
-- Run this in your Supabase SQL editor

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Campaigns table
CREATE TABLE IF NOT EXISTS public.campaigns (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    status TEXT DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'completed', 'upcoming', 'on_hold')),
    start_date TIMESTAMP WITH TIME ZONE,
    end_date TIMESTAMP WITH TIME ZONE
);

-- Leads table
CREATE TABLE IF NOT EXISTS public.leads (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    name TEXT NOT NULL,
    email TEXT,
    phone TEXT,
    status TEXT DEFAULT 'not_contacted' CHECK (status IN ('not_contacted', 'attempted', 'contacted', 'qualified', 'converted'))
);

-- Learners table
CREATE TABLE IF NOT EXISTS public.learners (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    name TEXT NOT NULL,
    email TEXT,
    course_id UUID,
    progress INTEGER DEFAULT 0 CHECK (progress >= 0 AND progress <= 100)
);

-- Courses table
CREATE TABLE IF NOT EXISTS public.courses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    duration INTEGER, -- Duration in hours
    trainer_id UUID
);

-- Trainers table
CREATE TABLE IF NOT EXISTS public.trainers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    name TEXT NOT NULL,
    email TEXT,
    expertise TEXT
);

-- Opportunities table
CREATE TABLE IF NOT EXISTS public.opportunities (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    value DECIMAL(10,2),
    status TEXT DEFAULT 'open' CHECK (status IN ('open', 'in_progress', 'closed_won', 'closed_lost'))
);

-- Add foreign key constraints
ALTER TABLE public.learners 
ADD CONSTRAINT fk_learners_course 
FOREIGN KEY (course_id) REFERENCES public.courses(id);

ALTER TABLE public.courses 
ADD CONSTRAINT fk_courses_trainer 
FOREIGN KEY (trainer_id) REFERENCES public.trainers(id);

-- Enable Row Level Security (RLS) for all tables
ALTER TABLE public.campaigns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leads ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.learners ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.courses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trainers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.opportunities ENABLE ROW LEVEL SECURITY;

-- Create policies for public access (adjust based on your security requirements)
-- For development purposes, allowing all operations. In production, you'd want more restrictive policies.

-- Campaigns policies
CREATE POLICY "Enable all operations for campaigns" ON public.campaigns
FOR ALL USING (true);

-- Leads policies
CREATE POLICY "Enable all operations for leads" ON public.leads
FOR ALL USING (true);

-- Learners policies
CREATE POLICY "Enable all operations for learners" ON public.learners
FOR ALL USING (true);

-- Courses policies
CREATE POLICY "Enable all operations for courses" ON public.courses
FOR ALL USING (true);

-- Trainers policies
CREATE POLICY "Enable all operations for trainers" ON public.trainers
FOR ALL USING (true);

-- Opportunities policies
CREATE POLICY "Enable all operations for opportunities" ON public.opportunities
FOR ALL USING (true);

-- Insert some sample data
INSERT INTO public.trainers (name, email, expertise) VALUES
('John Smith', 'john.smith@skillcapital.com', 'Digital Marketing'),
('Sarah Johnson', 'sarah.johnson@skillcapital.com', 'Leadership Development'),
('Mike Chen', 'mike.chen@skillcapital.com', 'Technical Training')
ON CONFLICT DO NOTHING;

INSERT INTO public.courses (title, description, duration, trainer_id) VALUES
('Digital Marketing Fundamentals', 'Comprehensive course covering digital marketing basics', 40, (SELECT id FROM public.trainers WHERE name = 'John Smith')),
('Leadership Excellence', 'Advanced leadership skills for managers', 30, (SELECT id FROM public.trainers WHERE name = 'Sarah Johnson')),
('Full Stack Development', 'Complete web development bootcamp', 120, (SELECT id FROM public.trainers WHERE name = 'Mike Chen'))
ON CONFLICT DO NOTHING;

-- Success message
DO $$
BEGIN
    RAISE NOTICE '✅ Database setup completed successfully!';
    RAISE NOTICE '📋 Tables created: campaigns, leads, learners, courses, trainers, opportunities';
    RAISE NOTICE '🔒 Row Level Security enabled with development policies';
    RAISE NOTICE '📊 Sample data inserted for trainers and courses';
END $$;