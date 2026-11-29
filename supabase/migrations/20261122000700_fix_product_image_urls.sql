-- Update product_images to use repository-hosted product assets
--
-- Only runs where 20261122000300's sample catalogue exists (the live project); no-op elsewhere.
-- NOTE: as originally applied on the live project this was an unfiltered `DELETE FROM public.product_images`,
-- which also removed the photos of every other product. It is now limited to the 12 sample products so a
-- re-run (or a new environment) can never wipe the rest of the catalogue's images.

DO $seed$
BEGIN
IF EXISTS (SELECT 1 FROM public.products WHERE slug = 'portable-car-vacuum') THEN
DELETE FROM public.product_images
WHERE product_id IN (
  SELECT id FROM public.products WHERE slug IN (
    'portable-car-vacuum', 'solar-power-bank-30000', 'portable-blender-bottle', 'smart-wifi-camera',
    'portable-neck-fan', 'waterproof-bluetooth-speaker', 'electric-lunch-box-warmer',
    'car-phone-mount-wireless-charger', 'emergency-rechargeable-bulb', 'mini-sewing-machine-portable',
    'digital-bathroom-scale', 'wireless-door-window-alarm'
  )
);

INSERT INTO public.product_images (product_id, url, alt, sort_order)
VALUES
  ((SELECT id FROM public.products WHERE slug = 'portable-car-vacuum'), '/images/products/car-vacuum-1.webp', 'Portable Car Vacuum Cleaner', 0),
  ((SELECT id FROM public.products WHERE slug = 'solar-power-bank-30000'), '/images/products/solar-powerbank.webp', 'Solar Power Bank 30,000mAh', 0),
  ((SELECT id FROM public.products WHERE slug = 'portable-blender-bottle'), '/images/products/ph-portable-usb-juice-blender.webp', 'Portable USB Blender Bottle', 0),
  ((SELECT id FROM public.products WHERE slug = 'smart-wifi-camera'), '/images/products/ph-wifi-360-security-camera.webp', 'Smart WiFi Security Camera', 0),
  ((SELECT id FROM public.products WHERE slug = 'portable-neck-fan'), '/images/products/ph-bladeless-neck-fan.webp', 'Bladeless Neck Fan Rechargeable', 0),
  ((SELECT id FROM public.products WHERE slug = 'waterproof-bluetooth-speaker'), '/images/products/bluetooth-speaker.webp', 'Waterproof Bluetooth Speaker', 0),
  ((SELECT id FROM public.products WHERE slug = 'electric-lunch-box-warmer'), '/images/products/ph-electric-lunch-box-warmer.webp', 'Electric Lunch Box Food Warmer', 0),
  ((SELECT id FROM public.products WHERE slug = 'car-phone-mount-wireless-charger'), '/images/products/ph-magnetic-car-phone-holder.webp', 'Car Phone Mount with Wireless Charging', 0),
  ((SELECT id FROM public.products WHERE slug = 'emergency-rechargeable-bulb'), '/images/products/ph-solar-emergency-bulb-3pack.webp', 'Rechargeable LED Emergency Bulb', 0),
  ((SELECT id FROM public.products WHERE slug = 'mini-sewing-machine-portable'), '/images/products/mini-sewing-machine.webp', 'Portable Handheld Sewing Machine', 0),
  ((SELECT id FROM public.products WHERE slug = 'digital-bathroom-scale'), '/images/products/ph-digital-kitchen-scale-10kg.webp', 'Digital Body Weight Scale', 0),
  ((SELECT id FROM public.products WHERE slug = 'wireless-door-window-alarm'), '/images/products/door-alarm.webp', 'Wireless Door Window Alarm Sensor', 0);
END IF;
END $seed$;
