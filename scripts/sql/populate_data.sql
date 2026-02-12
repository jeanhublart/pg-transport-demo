-- Insertion des leads
INSERT INTO leads (email, first_name, last_name, company, phone, country, status, created_at)
SELECT
    'lead' || i || '@company' || (i % 50) || '.com',
    'FirstName' || i,
    'LastName' || i,
    'Company ' || (i % 80 + 1),
    '+33 6 ' || lpad(((random() * 100000000)::INTEGER)::text, 8, '0'),
    CASE (random() * 5)::INTEGER
        WHEN 0 THEN 'France'
        WHEN 1 THEN 'USA'
        WHEN 2 THEN 'UK'
        WHEN 3 THEN 'Germany'
        WHEN 4 THEN 'Spain'
        ELSE 'Canada'
    END,
    CASE (random() * 10)::INTEGER
        WHEN 0 THEN 'new'
        WHEN 1 THEN 'new'
        WHEN 2 THEN 'new'
        WHEN 3 THEN 'contacted'
        WHEN 4 THEN 'contacted'
        WHEN 5 THEN 'qualified'
        WHEN 6 THEN 'qualified'
        WHEN 7 THEN 'customer'
        WHEN 8 THEN 'customer'
        ELSE 'inactive'
    END,
    CURRENT_TIMESTAMP - (random() * INTERVAL '730 days')
FROM generate_series(1, :num_leads) AS i;

-- Insertion des interactions (2-6 par lead)
INSERT INTO interactions (lead_id, type, description, created_at)
SELECT
    l.id,
    CASE (random() * 6)::INTEGER
        WHEN 0 THEN 'email_opened'
        WHEN 1 THEN 'link_clicked'
        WHEN 2 THEN 'page_visited'
        WHEN 3 THEN 'form_submitted'
        WHEN 4 THEN 'call_made'
        WHEN 5 THEN 'demo_requested'
        ELSE 'download'
    END,
    'Interaction ' || i.n || ' for lead ' || l.id,
    l.created_at + (random() * (CURRENT_TIMESTAMP - l.created_at))
FROM leads l
CROSS JOIN LATERAL (
    SELECT n FROM generate_series(1, 2 + (random() * 4)::int) AS n
) AS i(n);

-- Insertion des purchases (0-4 par lead)
INSERT INTO purchases (lead_id, product, amount, created_at)
SELECT
    l.id,
    CASE (random() * 5)::INTEGER
        WHEN 0 THEN 'Subscription Basic'
        WHEN 1 THEN 'Subscription Pro'
        WHEN 2 THEN 'Subscription Enterprise'
        WHEN 3 THEN 'Consulting Package'
        WHEN 4 THEN 'Training Course'
        ELSE 'Custom Solution'
    END,
    (
        CASE (random() * 5)::INTEGER
            WHEN 0 THEN 49 + random() * 150
            WHEN 1 THEN 49 + random() * 150
            WHEN 2 THEN 200 + random() * 300
            WHEN 3 THEN 200 + random() * 300
            ELSE 500 + random() * 2000
        END
    )::DECIMAL(10,2),
    l.created_at + (random() * (CURRENT_TIMESTAMP - l.created_at))
FROM leads l
CROSS JOIN LATERAL (
    SELECT n FROM generate_series(1, (random() * 4)::int) AS n
) AS p(n);

-- Statistiques
SELECT
    (SELECT COUNT(*) FROM leads) as total_leads,
    (SELECT COUNT(*) FROM interactions) as total_interactions,
    (SELECT COUNT(*) FROM purchases) as total_purchases;
