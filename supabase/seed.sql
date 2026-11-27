-- Sample complaints for a local demo user. The Flutter app also keeps these
-- on device so the stage demo works with no network.
insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password,
  email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at
) values (
  '00000000-0000-0000-0000-000000000000',
  '11111111-1111-4111-8111-111111111111',
  'authenticated',
  'authenticated',
  'demo@shikayat.local',
  crypt('demo-password', gen_salt('bf')),
  now(),
  '{"provider":"email","providers":["email"]}',
  '{}',
  now(),
  now()
) on conflict (id) do nothing;

insert into complaints (
  user_id, reference_id, raw_transcript, language, category, sub_issue,
  location_text, since_when, urgency, department, portal, portal_url,
  formal_complaint_en, formal_complaint_local, status, created_at, due_at
) values
(
  '11111111-1111-4111-8111-111111111111',
  'SHK-261127-0042',
  'गली में पानी नहीं आ रहा',
  'hi', 'water_supply', 'पानी नहीं आ रहा',
  'Rohini Sector 7', '3 दिन', 'medium', 'Delhi Jal Board', 'municipal', 'https://djb.gov.in/',
  'Subject: No water supply in Rohini Sector 7.',
  'विषय: Rohini Sector 7 में पानी नहीं आ रहा।',
  'filed', now(), now() + interval '21 days'
),
(
  '11111111-1111-4111-8111-111111111111',
  'SHK-261119-0031',
  'स्ट्रीटलाइट खराब है',
  'hi', 'streetlights', 'स्ट्रीटलाइट खराब',
  null, '8 दिन', 'medium', 'Municipal street lighting', 'municipal', 'https://pgportal.gov.in/',
  'Subject: Streetlight not working.',
  'विषय: स्ट्रीटलाइट खराब है।',
  'in_progress', now() - interval '8 days', now() - interval '8 days' + interval '21 days'
),
(
  '11111111-1111-4111-8111-111111111111',
  'SHK-261106-0017',
  'राशन कार्ड अटका है',
  'hi', 'ration', 'राशन कार्ड अटका है',
  null, '2 महीने', 'medium', 'Food and Civil Supplies', 'state', 'https://pgportal.gov.in/',
  'Subject: Ration card is stuck.',
  'विषय: राशन कार्ड अटका है।',
  'filed', now() - interval '20 days', now() - interval '20 days' + interval '21 days'
)
on conflict (reference_id) do nothing;
