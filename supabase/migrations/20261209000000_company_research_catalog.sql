create table public.company_catalog (
  id uuid primary key default gen_random_uuid(),
  company_name text not null,
  domain text not null unique,
  alternate_domains text[] not null default '{}',
  ticker text not null unique,
  cik text not null unique,
  industry text not null,
  headquarters text not null,
  chief_executive text not null,
  employee_count integer not null check (employee_count > 0),
  annual_revenue numeric(20, 2) not null check (annual_revenue > 0),
  revenue_currency text not null default 'USD',
  revenue_fiscal_year smallint not null,
  founded_year smallint not null,
  company_summary text not null,
  source_urls jsonb not null default '{}'::jsonb,
  data_as_of text not null,
  created_at timestamptz not null default now()
);

alter table public.leads
  add column company_ticker text not null default '',
  add column company_cik text not null default '',
  add column headquarters text not null default '',
  add column chief_executive text not null default '',
  add column employee_count integer,
  add column annual_revenue numeric(20, 2),
  add column revenue_currency text not null default 'USD',
  add column revenue_fiscal_year smallint,
  add column founded_year smallint,
  add column company_summary text not null default '',
  add column company_data_source text not null default 'manual'
    check (company_data_source in ('catalog', 'unverified_ai', 'manual')),
  add column company_data_as_of text,
  add column company_sources jsonb not null default '{}'::jsonb,
  add column company_data_note text not null default '';

alter table public.company_catalog enable row level security;

create policy "Authenticated users read company catalog"
  on public.company_catalog for select to authenticated
  using (true);

grant select on public.company_catalog to authenticated;

insert into public.company_catalog (
  company_name,
  domain,
  alternate_domains,
  ticker,
  cik,
  industry,
  headquarters,
  chief_executive,
  employee_count,
  annual_revenue,
  revenue_currency,
  revenue_fiscal_year,
  founded_year,
  company_summary,
  source_urls,
  data_as_of
)
values
(
  'Walmart Inc.', 'walmart.com', '{}', 'WMT', '0000104169',
  'Retail', 'Bentonville, Arkansas', 'Doug McMillon', 2100000,
  680985000000, 'USD', 2025, 1962,
  'Retailer operating stores, e-commerce platforms, and Sam''s Club.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Walmart',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000104169&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Amazon.com, Inc.', 'amazon.com', '{}', 'AMZN', '0001018724',
  'Retail and cloud computing', 'Seattle, Washington', 'Andy Jassy', 1556000,
  637959000000, 'USD', 2024, 1994,
  'E-commerce marketplace and cloud provider with logistics and digital services.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Amazon_(company)',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0001018724&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Apple Inc.', 'apple.com', '{}', 'AAPL', '0000320193',
  'Technology', 'Cupertino, California', 'Tim Cook', 164000,
  391035000000, 'USD', 2024, 1976,
  'Designs consumer electronics, software, and digital services.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Apple_Inc.',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000320193&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Berkshire Hathaway Inc.', 'berkshirehathaway.com', '{}', 'BRK.B', '0001067983',
  'Conglomerate', 'Omaha, Nebraska', 'Warren Buffett', 392400,
  371433000000, 'USD', 2024, 1839,
  'Diversified holding company with insurance, energy, rail, manufacturing, and retail businesses.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Berkshire_Hathaway',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0001067983&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Alphabet Inc.', 'abc.xyz', ARRAY['google.com'], 'GOOGL', '0001652044',
  'Technology and cloud computing', 'Mountain View, California', 'Sundar Pichai', 183323,
  350018000000, 'USD', 2024, 2015,
  'Technology holding company whose businesses include Google Search, Android, YouTube, and cloud services.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Alphabet_Inc.',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0001652044&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Exxon Mobil Corporation', 'exxonmobil.com', '{}', 'XOM', '0000034088',
  'Petroleum and energy', 'Spring, Texas', 'Darren Woods', 60900,
  349595000000, 'USD', 2024, 1999,
  'Integrated energy company active in oil and gas production, refining, and energy products.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/ExxonMobil',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000034088&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'JPMorgan Chase & Co.', 'jpmorganchase.com', '{}', 'JPM', '0000019617',
  'Financial services', 'New York City, New York', 'Jamie Dimon', 317233,
  278906000000, 'USD', 2024, 2000,
  'Global financial services company spanning consumer banking, commercial banking, and investment banking.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/JPMorgan_Chase',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000019617&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Costco Wholesale Corporation', 'costco.com', '{}', 'COST', '0000909832',
  'Retail', 'Issaquah, Washington', 'Ron Vachris', 333000,
  254453000000, 'USD', 2024, 1983,
  'Membership warehouse retailer operating clubs and e-commerce services.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Costco',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000909832&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Microsoft Corporation', 'microsoft.com', '{}', 'MSFT', '0000789019',
  'Technology and cloud computing', 'Redmond, Washington', 'Satya Nadella', 228000,
  245122000000, 'USD', 2024, 1975,
  'Enterprise software, cloud infrastructure, productivity tools, and devices.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Microsoft',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000789019&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Chevron Corporation', 'chevron.com', '{}', 'CVX', '0000093410',
  'Petroleum and energy', 'Houston, Texas', 'Mike Wirth', 45298,
  202792000000, 'USD', 2024, 1879,
  'Integrated energy company engaged in oil and gas production, refining, and energy products.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Chevron_Corporation',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000093410&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Bank of America Corporation', 'bankofamerica.com', '{}', 'BAC', '0000070858',
  'Financial services', 'Charlotte, North Carolina', 'Brian Moynihan', 213193,
  192434000000, 'USD', 2024, 1998,
  'Financial institution serving consumer, small business, commercial, and institutional clients.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Bank_of_America',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000070858&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'General Motors Company', 'gm.com', '{}', 'GM', '0001467858',
  'Automotive', 'Detroit, Michigan', 'Mary Barra', 162000,
  187442000000, 'USD', 2024, 1908,
  'Automotive manufacturer producing vehicles under Chevrolet, Buick, GMC, and Cadillac brands.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/General_Motors',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0001467858&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Ford Motor Company', 'ford.com', '{}', 'F', '0000037996',
  'Automotive', 'Dearborn, Michigan', 'Jim Farley', 171000,
  184992000000, 'USD', 2024, 1903,
  'Automotive manufacturer producing Ford and Lincoln vehicles and mobility services.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Ford_Motor_Company',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000037996&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Meta Platforms, Inc.', 'meta.com', ARRAY['facebook.com', 'fb.com'], 'META', '0001326801',
  'Technology and social media', 'Menlo Park, California', 'Mark Zuckerberg', 74067,
  164501000000, 'USD', 2024, 2004,
  'Technology company operating social platforms and developing virtual and augmented reality products.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Meta_Platforms',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0001326801&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'The Home Depot, Inc.', 'homedepot.com', '{}', 'HD', '0000354950',
  'Retail', 'Atlanta, Georgia', 'Ted Decker', 470100,
  159514000000, 'USD', 2024, 1978,
  'Home improvement retailer operating stores and online shopping services.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/The_Home_Depot',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000354950&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Verizon Communications Inc.', 'verizon.com', '{}', 'VZ', '0000732712',
  'Telecommunications', 'New York City, New York', 'Hans Vestberg', 99600,
  134788000000, 'USD', 2024, 1983,
  'Telecommunications company providing wireless, broadband, and network services.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Verizon_Communications',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000732712&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'NVIDIA Corporation', 'nvidia.com', '{}', 'NVDA', '0001045810',
  'Technology and semiconductors', 'Santa Clara, California', 'Jensen Huang', 36000,
  130497000000, 'USD', 2025, 1993,
  'Semiconductor and computing company designing GPUs, AI platforms, and data-center products.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Nvidia',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0001045810&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'The Goldman Sachs Group, Inc.', 'goldmansachs.com', '{}', 'GS', '0000886982',
  'Financial services', 'New York City, New York', 'David Solomon', 46500,
  126853000000, 'USD', 2024, 1869,
  'Financial services firm focused on investment banking, markets, and asset management.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Goldman_Sachs',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000886982&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Wells Fargo & Company', 'wellsfargo.com', '{}', 'WFC', '0000072971',
  'Financial services', 'San Francisco, California', 'Charlie Scharf', 217502,
  125397000000, 'USD', 2024, 1852,
  'Financial services company offering banking, lending, investment, and wealth-management services.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Wells_Fargo',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000072971&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Comcast Corporation', 'comcast.com', ARRAY['comcastcorporation.com'], 'CMCSA', '0001166691',
  'Media and telecommunications', 'Philadelphia, Pennsylvania', 'Brian Roberts', 182000,
  123731000000, 'USD', 2024, 1963,
  'Media and technology company operating broadband, cable, and NBCUniversal businesses.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Comcast',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0001166691&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'AT&T Inc.', 'att.com', '{}', 'T', '0000732717',
  'Telecommunications', 'Dallas, Texas', 'John Stankey', 140990,
  122336000000, 'USD', 2024, 1983,
  'Telecommunications company providing wireless, broadband, and connectivity services.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/AT%26T',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000732717&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Morgan Stanley', 'morganstanley.com', '{}', 'MS', '0000895421',
  'Financial services', 'New York City, New York', 'Ted Pick', 80478,
  107285000000, 'USD', 2024, 1935,
  'Financial services firm providing investment banking, wealth management, and institutional securities.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Morgan_Stanley',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000895421&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Target Corporation', 'target.com', '{}', 'TGT', '0000027419',
  'Retail', 'Minneapolis, Minnesota', 'Brian Cornell', 440000,
  106566000000, 'USD', 2024, 1902,
  'General merchandise retailer operating physical stores and digital shopping services.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Target_Corporation',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000027419&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Tesla, Inc.', 'tesla.com', '{}', 'TSLA', '0001318605',
  'Automotive and energy', 'Austin, Texas', 'Elon Musk', 125665,
  97690000000, 'USD', 2024, 2003,
  'Electric-vehicle and clean-energy company producing vehicles, battery storage, and energy products.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Tesla,_Inc.',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0001318605&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Dell Technologies Inc.', 'dell.com', '{}', 'DELL', '0001571996',
  'Technology', 'Round Rock, Texas', 'Michael Dell', 108000,
  95567000000, 'USD', 2025, 1984,
  'Technology company selling computers, infrastructure, and IT services.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Dell_Technologies',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0001571996&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'PepsiCo, Inc.', 'pepsico.com', '{}', 'PEP', '0000077476',
  'Food and beverage', 'Purchase, New York', 'Ramon Laguarta', 319000,
  91854000000, 'USD', 2024, 1965,
  'Food and beverage company with brands including Pepsi, Lay''s, Gatorade, and Quaker.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/PepsiCo',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000077476&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'The Walt Disney Company', 'thewaltdisneycompany.com', ARRAY['disney.com'], 'DIS', '0001744489',
  'Media and entertainment', 'Burbank, California', 'Bob Iger', 205040,
  91361000000, 'USD', 2024, 1923,
  'Entertainment company producing films, television, theme parks, and streaming services.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/The_Walt_Disney_Company',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0001744489&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'United Parcel Service, Inc.', 'ups.com', '{}', 'UPS', '0001090727',
  'Transportation and logistics', 'Atlanta, Georgia', 'Carol Tomé', 372180,
  91070000000, 'USD', 2024, 1907,
  'Package delivery and logistics company serving businesses and consumers.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/United_Parcel_Service',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0001090727&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'Johnson & Johnson', 'jnj.com', '{}', 'JNJ', '0000200406',
  'Healthcare and pharmaceuticals', 'New Brunswick, New Jersey', 'Joaquin Duato', 138100,
  88821000000, 'USD', 2024, 1886,
  'Healthcare company with pharmaceutical and medical-technology businesses.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/Johnson_%26_Johnson',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0000200406&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
),
(
  'FedEx Corporation', 'fedex.com', '{}', 'FDX', '0001048911',
  'Transportation and logistics', 'Memphis, Tennessee', 'Raj Subramaniam', 422100,
  87693000000, 'USD', 2024, 1971,
  'Transportation and logistics company providing express shipping and supply-chain services.',
  jsonb_build_object(
    'Fortune 500 2025 company ranking', 'https://en.wikipedia.org/wiki/List_of_largest_companies_in_the_United_States_by_revenue',
    'Company profile', 'https://en.wikipedia.org/wiki/FedEx',
    'SEC filings', 'https://www.sec.gov/edgar/browse/?CIK=0001048911&owner=exclude'
  ),
  'Fortune 500 2025 ranking (mostly FY2024)'
);
