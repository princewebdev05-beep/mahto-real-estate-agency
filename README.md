# Mahto Real Estate Agency

A mobile-first real estate website focused on plots and land, while supporting houses, flats, commercial properties, and other property types. The platform is intended to connect both customers and brokers for buying and selling, with clear enquiries and transparent agreed brokerage terms.

## Business details

- **Agency:** Mahto Real Estate Agency
- **Founder and Owner:** Sri Vishnu Mahto
- **CEO:** Prince Mahto
- **Operating since:** 2020 (provided by the business; verify before making any additional longevity claims)
- **Phone / WhatsApp:** 9031877384
- **Email:** princewebdev05@gmail.com
- **Tagline / positioning:** Property discovery and connections for customers and brokers.

## Product principles

- Show only genuine, currently active listings approved by an administrator.
- Never fabricate properties, prices, reviews, availability, registration details, or verification claims.
- Distinguish customer and broker journeys while allowing both groups to enquire about buying and selling.
- Brokers must only submit listings they own or are authorized to market; moderation and reporting workflows should be planned from the start.
- Explain brokerage terms clearly and obtain agreement before services that incur a fee.
- Encourage independent property, title, approval, and document checks by qualified professionals. A listing or administrative review must never be presented as a legal guarantee.
- Collect only necessary enquiry data, disclose its use, and protect it with server-side validation, rate limiting, and spam controls.
- Follow applicable Indian and state-specific real estate requirements, including RERA obligations where applicable. Obtain professional legal review of the final policies and operating model.

## Planned journeys

### Customers
- Search properties by locality/district, type, budget, and area.
- View active approved listings and request more information or a visit.
- Submit a requirement to buy or sell a property.
- Contact the agency by phone, WhatsApp, or email.

### Brokers
- Register interest as a broker and provide contact/business details.
- Submit buy/sell requirements and propose property listings.
- Track enquiry status and communicate through approved contact channels.
- Listings remain unpublished until reviewed and approved by an administrator.

## Proposed pages

1. Home
2. Properties and filters
3. Property details
4. Customer connection / enquiry
5. Broker connection / broker enquiry
6. Submit a property / sell a property
7. Brokerage Policy
8. About Us
9. Contact Us
10. Property Verification Disclaimer
11. Privacy Policy
12. Terms & Conditions
13. Complaints Policy
14. Cookie Policy

## Initial feature roadmap

- Responsive, accessible navigation and click-to-call / WhatsApp links.
- Property search and reset filters.
- Admin-controlled listing approval and active/inactive status.
- Customer and broker pathways with buy/sell intent.
- Secure enquiry forms with server-side validation, rate limiting, consent disclosure, and spam protection.
- Clear enquiry status and lead management for authorized staff via `/admin` (see `README-CLOUDFLARE.md`).
- Genuine image uploads or licensed property photography; no invented listings or representative images presented as actual properties.
- SEO metadata, canonical URLs, robots directives, sitemap, and structured data only where factual and appropriate.
- Reporting and moderation for inaccurate, unauthorized, duplicate, or suspicious listings.
- Privacy-aware data retention and access controls.

## Build approach

The website will be developed page by page as directed by the owner. Research informs recommendations, but features will be added deliberately rather than bloating the first release. The site is static HTML/CSS/JS served by Cloudflare Pages with Pages Functions (`functions/`) for the API, Neon Postgres (`schema.sql`) for storage, and HMAC-signed session cookies for `/admin` authentication.

## Repository

Public repository: https://github.com/aceyash-dev/mahto-real-estate-agency

## Before launch

- Confirm the precise operating location and service area.
- Verify business identity, role titles, and the claim that operations began in 2020 before presenting them as independently verified facts.
- Decide the legal operating model: agency/brokerage, listing platform, or both. This materially affects required disclosures, contracts, and regulatory duties.
- Review applicable RERA registration and advertising requirements with a qualified professional.
- Finalize privacy, terms, brokerage, complaints, and cookie policies for the actual data flows and services.
- Connect and test a real backend before accepting or storing customer enquiries.
