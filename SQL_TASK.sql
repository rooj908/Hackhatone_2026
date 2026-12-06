
-- phase 2

SELECT 'customers' AS table_name, COUNT(*) AS total_rows
FROM [Service].[customers]

UNION ALL

SELECT 'services', COUNT(*)
FROM [Service].[Sahulat_Data_Pack]

UNION ALL

SELECT 'providers', COUNT(*)
FROM [Service].[providers]

UNION ALL

SELECT 'bookings', COUNT(*)
FROM [Service].[bookings]

UNION ALL

SELECT 'payments', COUNT(*)
FROM [Service].[payments]

UNION ALL

SELECT 'reviews', COUNT(*)
FROM [Service].[reviews] ;


-- Primary Key uniqueness check

SELECT 'customers' AS table_name,
       COUNT(*) AS total_rows,
       COUNT(DISTINCT customer_id) AS unique_ids
FROM [Service].[customers]
UNION ALL

SELECT 'services',
       COUNT(*),
       COUNT(DISTINCT service_id)
FROM [Service].[Sahulat_Data_Pack]

UNION ALL

SELECT 'providers',
       COUNT(*),
       COUNT(DISTINCT provider_id)
FROM [Service].[providers]

UNION ALL

SELECT 'bookings',
       COUNT(*),
       COUNT(DISTINCT booking_id)
FROM [Service].[bookings]

UNION ALL

SELECT 'payments',
       COUNT(*),
       COUNT(DISTINCT payment_id)
FROM [Service].[payments]

UNION ALL

SELECT 'reviews',
       COUNT(*),
       COUNT(DISTINCT review_id)
FROM [Service].[reviews];

-- Foreign Key check

SELECT 'Bookings -> Customers' AS relationship,
       COUNT(*) AS orphan_rows
FROM [Service].[bookings] b
LEFT JOIN [Service].[customers] c
    ON b.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT 'Bookings -> Providers', COUNT(*)
FROM [Service].[bookings] b
LEFT JOIN [Service].[providers] p
    ON b.provider_id = p.provider_id
WHERE p.provider_id IS NULL

UNION ALL

SELECT 'Bookings -> Services', COUNT(*)
FROM [Service].[bookings] b
LEFT JOIN [Service].[Sahulat_Data_Pack] s
    ON b.service_id = s.service_id
WHERE s.service_id IS NULL

UNION ALL

SELECT 'Providers -> Services', COUNT(*)
FROM [Service].[providers] p
LEFT JOIN [Service].[services] s
    ON p.service_id = s.service_id
WHERE s.service_id IS NULL

UNION ALL

SELECT 'Payments -> Bookings', COUNT(*)
FROM [Service].[payments] p
LEFT JOIN [Service].[bookings] b
    ON p.booking_id = b.booking_id
WHERE b.booking_id IS NULL

UNION ALL

SELECT 'Reviews -> Bookings', COUNT(*)
FROM [Service].[reviews] r
LEFT JOIN [Service].[bookings] b
    ON r.booking_id = b.booking_id
WHERE b.booking_id IS NULL;

-- Actual PK aur FK constraints check

SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'Service'
ORDER BY TABLE_NAME, CONSTRAINT_TYPE;

-- Bookings ? Customers

ALTER TABLE [Service].[bookings]
ADD CONSTRAINT FK_bookings_customers
FOREIGN KEY (customer_id)
REFERENCES [Service].[customers](customer_id);

-- Bookings ? Providers

ALTER TABLE [Service].[bookings]
ADD CONSTRAINT FK_bookings_providers
FOREIGN KEY (provider_id)
REFERENCES [Service].[providers](provider_id);

-- Bookings ? Services

ALTER TABLE [Service].[bookings]
ADD CONSTRAINT FK_bookings_services
FOREIGN KEY (service_id)
REFERENCES [Service].[Sahulat_Data_Pack](service_id);

-- Data Type Change

ALTER TABLE [Service].[bookings]
ALTER COLUMN service_id NVARCHAR(10) NOT NULL;

-- Providers ? Services

ALTER TABLE [Service].[providers]
ADD CONSTRAINT FK_providers_services
FOREIGN KEY (service_id)
REFERENCES [Service].[Sahulat_Data_Pack](service_id);

-- Data type change

ALTER TABLE [Service].[providers]
ALTER COLUMN service_id NVARCHAR(10) NOT NULL;

--  FK_payments_bookings

ALTER TABLE [Service].[providers]
ADD CONSTRAINT FK_providers_services
FOREIGN KEY (service_id)
REFERENCES [Service].[Sahulat_Data_Pack](service_id);

-- FK_reviews_bookings

ALTER TABLE [Service].[payments]
ADD CONSTRAINT FK_payments_bookings
FOREIGN KEY (booking_id)
REFERENCES [Service].[bookings](booking_id);

-- FK_bookings_customers

ALTER TABLE [Service].[reviews]
ADD CONSTRAINT FK_reviews_bookings
FOREIGN KEY (booking_id)
REFERENCES [Service].[bookings](booking_id);

-- Foreign Keys verify 

SELECT
    fk.name AS foreign_key_name,
    SCHEMA_NAME(t.schema_id) AS schema_name,
    t.name AS child_table,
    rt.name AS parent_table
FROM sys.foreign_keys fk
INNER JOIN sys.tables t
    ON fk.parent_object_id = t.object_id
INNER JOIN sys.tables rt
    ON fk.referenced_object_id = rt.object_id
WHERE SCHEMA_NAME(t.schema_id) = 'Service'
ORDER BY t.name;




-- Pase 3

-- Q1: Monthly Bookings
   

SELECT
    YEAR(booked_at) AS booking_year,
    MONTH(booked_at) AS booking_month,
    COUNT(booking_id) AS total_bookings
FROM [Service].[bookings]
GROUP BY
    YEAR(booked_at),
    MONTH(booked_at)
ORDER BY
    booking_year,
    booking_month;

-- Q2: Top 10 Services by Revenue

SELECT TOP 10
    s.service_name,
    SUM(p.amount_pkr) AS total_revenue
FROM [Service].[payments] p
INNER JOIN [Service].[bookings] b
    ON p.booking_id = b.booking_id
INNER JOIN [Service].[Sahulat_Data_Pack] s
    ON b.service_id = s.service_id
GROUP BY
    s.service_name
ORDER BY
    total_revenue DESC;

-- Q3: Bookings by Status

SELECT
    status,
    COUNT(booking_id) AS total_bookings
FROM [Service].[bookings]
GROUP BY
    status
ORDER BY
    total_bookings DESC;


-- Q4: Customers and Revenue per Area

WITH CustomerArea AS
(
    SELECT
        area,
        COUNT(customer_id) AS total_customers
    FROM [Service].[customers]
    GROUP BY area
),
RevenueArea AS
(
    SELECT
        b.area,
        SUM(p.amount_pkr) AS total_revenue
    FROM [Service].[bookings] b
    INNER JOIN [Service].[payments] p
        ON b.booking_id = p.booking_id
    GROUP BY b.area
),
AllAreas AS
(
    SELECT area FROM CustomerArea
    UNION
    SELECT area FROM RevenueArea
)
SELECT
    a.area,
    ISNULL(c.total_customers, 0) AS total_customers,
    ISNULL(r.total_revenue, 0) AS total_revenue
FROM AllAreas a
LEFT JOIN CustomerArea c
    ON a.area = c.area
LEFT JOIN RevenueArea r
    ON a.area = r.area
ORDER BY
    total_revenue DESC;


-- Q5: Average Rating per Category
   
SELECT
    s.category,
    AVG(CAST(r.rating AS DECIMAL(10,2))) AS average_rating,
    COUNT(r.review_id) AS total_reviews
FROM [Service].[reviews] r
INNER JOIN [Service].[bookings] b
    ON r.booking_id = b.booking_id
INNER JOIN [Service].[Sahulat_Data_Pack] s
    ON b.service_id = s.service_id
GROUP BY
    s.category
HAVING
    COUNT(r.review_id) >= 50
ORDER BY
    average_rating DESC;


-- Q6: Payment Method Share with Average Amount

SELECT
    method,
    COUNT(payment_id) AS total_payments,
    CAST(
        COUNT(payment_id) * 100.0 /
        SUM(COUNT(payment_id)) OVER ()
        AS DECIMAL(10,2)
    ) AS payment_share_percent,
    AVG(CAST(amount_pkr AS DECIMAL(10,2))) AS average_amount
FROM [Service].[payments]
GROUP BY
    method
ORDER BY
    total_payments DESC;


-- Q7: Average Days from Booking to Scheduled Date per Area

SELECT
    area,
    AVG(
        CAST(DATEDIFF(DAY, booked_at, scheduled_for) AS DECIMAL(10,2))
    ) AS average_days
FROM [Service].[bookings]
GROUP BY
    area
ORDER BY
    average_days DESC;


-- Q8: Top 10 Providers by Revenue with Average Rating

WITH ProviderRevenue AS
(
    SELECT
        b.provider_id,
        SUM(p.amount_pkr) AS total_revenue
    FROM [Service].[bookings] b
    INNER JOIN [Service].[payments] p
        ON b.booking_id = p.booking_id
    GROUP BY
        b.provider_id
),
ProviderRating AS
(
    SELECT
        b.provider_id,
        AVG(CAST(r.rating AS DECIMAL(10,2))) AS average_rating
    FROM [Service].[bookings]  b
    INNER JOIN [Service].[reviews] r
        ON b.booking_id = r.booking_id
    GROUP BY
        b.provider_id
)
SELECT TOP 10
    pr.provider_id,
    pr.provider_name,
    rev.total_revenue,
    rat.average_rating
FROM ProviderRevenue rev
INNER JOIN [Service].[providers] pr
    ON rev.provider_id = pr.provider_id
LEFT JOIN ProviderRating rat
    ON rev.provider_id = rat.provider_id
ORDER BY
    rev.total_revenue DESC;


-- Q9: Monthly Revenue with Month-over-Month Growth

WITH MonthlyRevenue AS
(
    SELECT
        DATEFROMPARTS(YEAR(paid_at), MONTH(paid_at), 1) AS revenue_month,
        SUM(amount_pkr) AS total_revenue
    FROM [Service].[payments]
    GROUP BY
        YEAR(paid_at),
        MONTH(paid_at)
),
RevenueWithPrevious AS
(
    SELECT
        revenue_month,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY revenue_month
        ) AS previous_month_revenue
    FROM MonthlyRevenue
)
SELECT
    revenue_month,
    total_revenue,
    previous_month_revenue,
    CAST(
        (total_revenue - previous_month_revenue) * 100.0 /
        NULLIF(previous_month_revenue, 0)
        AS DECIMAL(10,2)
    ) AS growth_percent
FROM RevenueWithPrevious
ORDER BY
    revenue_month;


-- Q10: Top 3 Services by Revenue within Each Area

WITH ServiceAreaRevenue AS
(
    SELECT
        b.area,
        s.service_name,
        SUM(p.amount_pkr) AS total_revenue
    FROM [Service].[bookings] b
    INNER JOIN [Service].[Sahulat_Data_Pack] s
        ON b.service_id = s.service_id
    INNER JOIN [Service].[payments] p
        ON b.booking_id = p.booking_id
    GROUP BY
        b.area,
        s.service_name
),
RankedServices AS
(
    SELECT
        area,
        service_name,
        total_revenue,
        ROW_NUMBER() OVER (
            PARTITION BY area
            ORDER BY total_revenue DESC
        ) AS service_rank
    FROM ServiceAreaRevenue
)
SELECT
    area,
    service_name,
    total_revenue,
    service_rank
FROM RankedServices
WHERE service_rank <= 3
ORDER BY
    area,
    service_rank;


-- Q11: Average Quoted Price per Category

SELECT
    s.category,
    AVG(CAST(b.quoted_price_pkr AS DECIMAL(10,2))) AS average_quoted_price,
    COUNT(b.booking_id) AS total_bookings
FROM [Service].[bookings] b
INNER JOIN [Service].[Sahulat_Data_Pack] s
    ON b.service_id = s.service_id
GROUP BY
    s.category
ORDER BY
    average_quoted_price DESC;


-- Q12: Customers with More than 10 Bookings

SELECT
    c.customer_id,
    c.full_name,
    COUNT(b.booking_id) AS total_bookings
FROM [Service].[customers] c
INNER JOIN [Service].[bookings] b
    ON c.customer_id = b.customer_id
GROUP BY
    c.customer_id,
    c.full_name
HAVING
    COUNT(b.booking_id) > 10
ORDER BY
    total_bookings DESC;