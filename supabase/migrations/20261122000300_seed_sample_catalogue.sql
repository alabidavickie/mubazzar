-- Seed 12 sample products across 7 categories with inventory
-- All prices in kobo (bigint). 1500000 kobo = 15,000 Naira.
-- perk_style only allows 'gold' or 'neutral'.
-- image_badge_style allows 'navy','emerald','gold','bronze','red'.
-- search_vector is auto-generated, not inserted manually.
--
-- Data patch for the live project only. A fresh database (local PGlite, tests, a new Supabase
-- project) has no categories yet at migration time and gets its catalogue from the seed
-- (src/server/db/seed), and an already-seeded database has products: skip in both cases.

DO $seed$
BEGIN
IF EXISTS (SELECT 1 FROM public.categories) AND NOT EXISTS (SELECT 1 FROM public.products) THEN
WITH new_products AS (
  INSERT INTO public.products (slug, name, short_description, description, category_id, price_kobo, compare_at_kobo, sku, tags, image_badge, image_badge_style, image_badge_icon, perk_text, perk_icon, perk_style, delivery_note, delivery_note_icon, pod_available, warranty_months, specs, is_active, curated_rank, curated_label, seo_title, seo_description, rating_avg, review_count, sold_count)
  VALUES
    ('portable-car-vacuum', 'Portable Car Vacuum Cleaner',
     'Powerful handheld vacuum that lifts dust, crumbs and pet hair from every car corner.',
     'This compact yet powerful handheld vacuum cleaner is designed for Nigerian car owners who want a spotless interior without paying for car washes every week. With strong suction and multiple nozzles, it reaches between seats, into cup holders, and tight corners. Rechargeable battery lasts up to 30 minutes per charge.',
     (SELECT id FROM public.categories WHERE slug = 'car-tech'), 1500000, 2200000, 'MBZ-VAC-001',
     array['portable','vacuum','car','cleaning'], 'Best Seller', 'gold', 'star',
     'Free delivery in Lagos', 'local_shipping', 'neutral', '1-2 day delivery in Lagos', 'local_shipping',
     true, 6, '{"Battery": "2000mAh", "Suction": "6000Pa", "Weight": "450g", "Charge Time": "3-4 hours", "Runtime": "30 min"}'::jsonb,
     true, 1, 'Best Seller', 'Portable Car Vacuum Cleaner | MUBAZZAR', 'Buy portable car vacuum cleaner in Nigeria. Pay on delivery. Strong suction, rechargeable, multiple nozzles.', 4.5, 3, 127),
    ('solar-power-bank-30000', 'Solar Power Bank 30,000mAh',
     'Charge your phone anywhere with solar power. Never get stranded with a dead battery again.',
     'This 30,000mAh solar power bank is a lifesaver during power outages and travel. The built-in solar panel trickle-charges the battery in sunlight, while dual USB ports fast-charge two devices at once. Waterproof and rugged, it is built for Nigerian roads, farms, and outdoor adventures. LED flashlight included for emergencies.',
     (SELECT id FROM public.categories WHERE slug = 'solar-power'), 2800000, 3500000, 'MBZ-SOL-002',
     array['solar','power bank','charger','outdoor','emergency'], 'Trending', 'red', 'flash_on',
     '12-month warranty', 'verified', 'neutral', 'Ships nationwide', 'local_shipping',
     true, 12, '{"Capacity": "30,000mAh", "Solar": "5W panel", "USB Ports": "2x USB-A", "Fast Charge": "QC 3.0", "Waterproof": "IP67", "Flashlight": "Yes"}'::jsonb,
     true, 2, 'Trending', 'Solar Power Bank 30000mAh Nigeria | MUBAZZAR', 'Buy solar power bank 30000mAh in Nigeria. Solar charging, dual USB, waterproof, flashlight. Pay on delivery.', 4.7, 2, 89),
    ('portable-blender-bottle', 'Portable USB Blender Bottle',
     'Blend smoothies and shakes anywhere. USB-rechargeable, 6-blade design for smooth results.',
     'Make healthy smoothies, protein shakes, and baby food on the go with this portable USB blender bottle. The 6-blade stainless steel design crushes ice and frozen fruits in seconds. Simply charge via USB, add your ingredients, and press one button. Perfect for the office, gym, or travel. 400ml capacity, BPA-free.',
     (SELECT id FROM public.categories WHERE slug = 'kitchen'), 1200000, 1800000, 'MBZ-BLD-003',
     array['blender','smoothie','kitchen','portable','usb'], 'New Arrival', 'emerald', 'fiber_new',
     '6-blade stainless steel', 'verified', 'neutral', '1-3 day delivery', 'local_shipping',
     true, 6, '{"Capacity": "400ml", "Blades": "6 stainless steel", "Battery": "1500mAh", "Charge": "USB-C", "BPA-Free": "Yes"}'::jsonb,
     true, 3, 'New Arrival', 'Portable USB Blender Bottle Nigeria | MUBAZZAR', 'Buy portable USB blender bottle in Nigeria. 6-blade, smoothies, shakes, USB rechargeable. Pay on delivery.', 4.3, 2, 64),
    ('smart-wifi-camera', 'Smart WiFi Security Camera',
     'Watch your home from your phone. Night vision, motion alerts, and two-way audio.',
     'Monitor your home or office from anywhere in Nigeria with this smart WiFi security camera. The 1080p HD camera streams live video to your phone, with night vision for 24/7 coverage. Motion detection sends instant alerts, and the built-in mic and speaker let you talk to family or warn intruders. Supports up to 128GB SD card for recording.',
     (SELECT id FROM public.categories WHERE slug = 'security'), 3500000, 5000000, 'MBZ-CAM-004',
     array['security','camera','wifi','smart','home','surveillance'], 'Hot', 'red', 'local_fire_department',
     'Free 32GB SD card included', 'redeem', 'gold', 'Nationwide delivery', 'local_shipping',
     true, 12, '{"Resolution": "1080p HD", "Night Vision": "IR up to 10m", "Field of View": "110 degrees", "Two-Way Audio": "Yes", "Storage": "Up to 128GB SD", "App": "iOS & Android"}'::jsonb,
     true, 4, 'Hot', 'Smart WiFi Security Camera Nigeria | MUBAZZAR', 'Buy smart WiFi security camera in Nigeria. 1080p HD, night vision, motion alerts, two-way audio. Pay on delivery.', 4.6, 2, 73),
    ('portable-neck-fan', 'Bladeless Neck Fan Rechargeable',
     'Stay cool anywhere hands-free. Bladeless design, 3 speeds, 8-hour battery life.',
     'Beat the Nigerian heat with this wearable bladeless neck fan. The bladeless design is safe for kids and comfortable for all-day wear. Three speed settings let you adjust cooling, and the 2000mAh battery runs up to 8 hours on a single charge. Lightweight and quiet, it is perfect for commuting, outdoor events, or power outages.',
     (SELECT id FROM public.categories WHERE slug = 'smart-gadgets'), 950000, 1300000, 'MBZ-FAN-005',
     array['neck fan','portable','cooling','bladeless','rechargeable'], 'Trending', 'gold', 'star',
     '8-hour battery life', 'battery_full', 'neutral', '1-2 day delivery', 'local_shipping',
     true, 6, '{"Battery": "2000mAh", "Runtime": "4-8 hours", "Speeds": "3 levels", "Bladeless": "Yes", "Weight": "210g", "Noise": "<30dB"}'::jsonb,
     true, 5, 'Trending', 'Bladeless Neck Fan Rechargeable Nigeria | MUBAZZAR', 'Buy bladeless neck fan in Nigeria. Hands-free, 3 speeds, 8-hour battery, rechargeable. Pay on delivery.', 4.4, 2, 156),
    ('waterproof-bluetooth-speaker', 'Waterproof Bluetooth Speaker',
     'Loud, clear sound anywhere. IPX7 waterproof, 20-hour battery, deep bass.',
     'This waterproof Bluetooth speaker delivers powerful, room-filling sound with deep bass. IPX7 waterproof rating means it survives rain, pool splashes, and bathroom use. The 20-hour battery life keeps the party going all day. Pair two speakers for stereo sound. Perfect for outdoor events, beaches, and home use.',
     (SELECT id FROM public.categories WHERE slug = 'smart-gadgets'), 1800000, 2500000, 'MBZ-SPK-006',
     array['bluetooth speaker','waterproof','wireless','audio','bass'], 'Best Seller', 'gold', 'star',
     '20-hour battery', 'battery_full', 'neutral', 'Ships nationwide', 'local_shipping',
     true, 6, '{"Power": "20W", "Waterproof": "IPX7", "Battery": "20 hours", "Bluetooth": "5.3", "Pairing": "TWS stereo"}'::jsonb,
     true, 6, 'Best Seller', 'Waterproof Bluetooth Speaker Nigeria | MUBAZZAR', 'Buy waterproof Bluetooth speaker in Nigeria. IPX7, 20-hour battery, deep bass, TWS pairing. Pay on delivery.', 4.5, 2, 98),
    ('electric-lunch-box-warmer', 'Electric Lunch Box Food Warmer',
     'Hot meals anywhere. Plug in and your food warms in 20 minutes. No microwave needed.',
     'Enjoy hot, home-cooked meals at work or on the road with this electric lunch box food warmer. Simply plug into a car cigarette lighter or wall socket, and your food warms in 20 minutes. The stainless steel inner container is removable and dishwasher-safe. 1.5L capacity fits a full meal. Perfect for Nigerian workers who want real food, not cold sandwiches.',
     (SELECT id FROM public.categories WHERE slug = 'kitchen'), 850000, 1200000, 'MBZ-LUN-007',
     array['lunch box','food warmer','electric','kitchen','portable'], 'New', 'emerald', 'fiber_new',
     'Works in car and wall socket', 'flash_on', 'neutral', '1-3 day delivery', 'local_shipping',
     true, 6, '{"Capacity": "1.5L", "Power": "Car 12V / Wall 220V", "Material": "Stainless steel inner", "Heat Time": "20 min", "Removable": "Yes"}'::jsonb,
     true, null, null, 'Electric Lunch Box Food Warmer Nigeria | MUBAZZAR', 'Buy electric lunch box food warmer in Nigeria. Car and wall plug, stainless steel, 1.5L. Pay on delivery.', 4.2, 1, 42),
    ('car-phone-mount-wireless-charger', 'Car Phone Mount with Wireless Charging',
     'Hold your phone and charge it wirelessly while driving. Auto-clamp, one-hand operation.',
     'This smart car phone mount automatically clamps your phone when you place it near the sensor and charges it wirelessly while you drive. The 15W fast wireless charging keeps your battery topped up on long trips. Compatible with all Qi-enabled phones from 4.0 to 7.0 inches. Mounts on dashboard or air vent. One-hand operation for safe driving.',
     (SELECT id FROM public.categories WHERE slug = 'car-tech'), 1100000, 1600000, 'MBZ-MNT-008',
     array['car phone mount','wireless charging','car tech','phone holder'], null, 'navy', null,
     '15W fast wireless charging', 'flash_on', 'neutral', '1-2 day delivery', 'local_shipping',
     true, 6, '{"Charging": "15W Qi wireless", "Clamp": "Auto-sensor", "Phone Size": "4.0-7.0 inches", "Mount": "Dashboard or vent", "Power": "USB-C"}'::jsonb,
     true, null, null, 'Car Phone Mount Wireless Charging Nigeria | MUBAZZAR', 'Buy car phone mount with wireless charging in Nigeria. Auto-clamp, 15W, Qi-compatible. Pay on delivery.', 4.1, 1, 35),
    ('emergency-rechargeable-bulb', 'Rechargeable LED Emergency Bulb',
     'Light stays on when power goes off. Screw into any socket, charges while on.',
     'This rechargeable LED emergency bulb works as a normal light bulb but switches to battery power automatically when electricity cuts off. The built-in battery provides up to 4 hours of light after a full charge. Just screw it into any standard E27 socket. Perfect for Nigerian homes and businesses that experience frequent power outages. Energy-efficient 12W LED.',
     (SELECT id FROM public.categories WHERE slug = 'solar-power'), 650000, 950000, 'MBZ-BLB-009',
     array['emergency bulb','rechargeable','led','power outage','light'], 'Essential', 'gold', 'star',
     '4 hours backup light', 'lightbulb', 'gold', 'Ships nationwide', 'local_shipping',
     true, 12, '{"Wattage": "12W LED", "Battery Backup": "4 hours", "Socket": "E27 standard", "Charge": "Charges while plugged in", "Lifespan": "50,000 hours"}'::jsonb,
     true, 7, 'Essential', 'Rechargeable LED Emergency Bulb Nigeria | MUBAZZAR', 'Buy rechargeable LED emergency bulb in Nigeria. 4-hour backup, E27 socket, auto-switch. Pay on delivery.', 4.6, 1, 203),
    ('mini-sewing-machine-portable', 'Portable Handheld Sewing Machine',
     'Fix tears and hem clothes in seconds. No skill needed, battery operated.',
     'This portable handheld sewing machine is perfect for quick clothing repairs at home. Fix tears, loose hems, and buttons without a full-size machine or a tailor visit. Battery-operated and lightweight, it is easy enough for beginners. Comes pre-threaded and ready to use. Ideal for students, travelers, and busy Nigerian households.',
     (SELECT id FROM public.categories WHERE slug = 'problem-solvers'), 550000, 800000, 'MBZ-SEW-010',
     array['sewing machine','portable','handheld','repair','craft'], null, 'navy', null,
     'Beginner-friendly', 'verified', 'neutral', '1-3 day delivery', 'local_shipping',
     true, 3, '{"Power": "4x AA batteries", "Weight": "280g", "Pre-threaded": "Yes", "Skill Level": "Beginner"}'::jsonb,
     true, null, null, 'Portable Handheld Sewing Machine Nigeria | MUBAZZAR', 'Buy portable handheld sewing machine in Nigeria. Battery-operated, beginner-friendly, quick repairs. Pay on delivery.', 3.9, 1, 28),
    ('digital-bathroom-scale', 'Digital Body Weight Scale',
     'Track your weight accurately. Tempered glass, 180kg capacity, step-on technology.',
     'Monitor your health with this sleek digital bathroom scale. The tempered glass platform supports up to 180kg and gives accurate readings the moment you step on. Large LCD display is easy to read. Auto-off saves battery. Compact design fits any bathroom. Perfect for fitness tracking and health-conscious Nigerian families.',
     (SELECT id FROM public.categories WHERE slug = 'home-tech'), 750000, 1100000, 'MBZ-SCL-011',
     array['scale','bathroom','weight','health','fitness'], null, 'navy', null,
     '180kg capacity', 'monitor_weight', 'neutral', 'Ships nationwide', 'local_shipping',
     true, 6, '{"Capacity": "180kg", "Display": "LCD", "Platform": "Tempered glass", "Accuracy": "0.1kg", "Auto-off": "Yes", "Battery": "2x AAA"}'::jsonb,
     true, null, null, 'Digital Body Weight Scale Nigeria | MUBAZZAR', 'Buy digital bathroom scale in Nigeria. 180kg, tempered glass, step-on, LCD display. Pay on delivery.', 4.3, 1, 51),
    ('wireless-door-window-alarm', 'Wireless Door Window Alarm Sensor',
     'Instant alerts when doors or windows open. Easy stick-on install, loud 120dB siren.',
     'Secure your home or shop with this wireless door and window alarm. The magnetic sensor triggers a 120dB siren the moment a door or window is opened. No wiring needed \u2014 just peel and stick the sensor to any door or window frame. Armed/disarmed with a remote control (included). Perfect for Nigerian homes, shops, and apartments that need affordable security.',
     (SELECT id FROM public.categories WHERE slug = 'security'), 450000, 700000, 'MBZ-ALM-012',
     array['door alarm','window alarm','security','wireless','sensor'], 'Budget Pick', 'emerald', 'savings',
     '120dB loud siren', 'notifications_active', 'neutral', '1-2 day delivery', 'local_shipping',
     true, 6, '{"Siren": "120dB", "Sensor": "Magnetic", "Install": "Peel and stick", "Remote": "Included", "Battery": "4x AAA"}'::jsonb,
     true, null, null, 'Wireless Door Window Alarm Nigeria | MUBAZZAR', 'Buy wireless door window alarm in Nigeria. 120dB siren, magnetic sensor, remote control. Pay on delivery.', 4.0, 1, 47)
  RETURNING id, slug
)
INSERT INTO public.inventory (product_id, hub_id, on_hand, reserved, batch_size, low_stock_threshold)
SELECT
  p.id, h.id,
  CASE h.code WHEN 'lagos' THEN 25 WHEN 'abuja' THEN 15 WHEN 'warehouse' THEN 40 END,
  0, 1,
  CASE h.code WHEN 'lagos' THEN 5 WHEN 'abuja' THEN 3 WHEN 'warehouse' THEN 8 END
FROM new_products p
CROSS JOIN public.hubs h;
END IF;
END $seed$;
