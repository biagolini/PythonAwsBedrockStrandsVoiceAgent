#!/bin/bash
# Seed script: populates the cars DynamoDB table with ~30 used cars
# Usage: export AWS_PROFILE=your-aws-profile && ./seed_cars.sh

TABLE="autobot-strands-cars-dev"
REGION="us-east-1"

put_car() {
  local id="$1" brand="$2" model="$3" year="$4" body_type="$5" mileage="$6" price="$7" color="$8" description="$9" available="${10}"
  aws dynamodb put-item \
    --table-name "$TABLE" \
    --region "$REGION" \
    --item "{
      \"car_id\":       {\"S\": \"$id\"},
      \"brand\":        {\"S\": \"$brand\"},
      \"model\":        {\"S\": \"$model\"},
      \"year\":         {\"N\": \"$year\"},
      \"body_type\":    {\"S\": \"$body_type\"},
      \"mileage\":      {\"N\": \"$mileage\"},
      \"price\":        {\"N\": \"$price\"},
      \"color\":        {\"S\": \"$color\"},
      \"description\":  {\"S\": \"$description\"},
      \"available\":    {\"S\": \"$available\"}
    }" && echo "OK: $brand $model ($year)" || echo "FAIL: $brand $model ($year)"
}

echo "Seeding $TABLE with used cars..."

# Sedans
put_car "toyota_corolla_2020_001" "Toyota" "Corolla" "2020" "sedan" "28000" "18500" "silver" "Reliable commuter with Toyota Safety Sense, backup camera, and excellent fuel economy. One owner, clean title." "yes"
put_car "honda_civic_2019_001" "Honda" "Civic" "2019" "sedan" "35000" "17800" "blue" "Sporty and fuel-efficient with Honda Sensing suite, Apple CarPlay, and a turbocharged engine. Well maintained." "yes"
put_car "hyundai_elantra_2022_001" "Hyundai" "Elantra" "2022" "sedan" "15000" "21000" "white" "Nearly new with bold styling, wireless Android Auto and Apple CarPlay, and a 10-year powertrain warranty." "yes"
put_car "nissan_altima_2018_001" "Nissan" "Altima" "2018" "sedan" "52000" "14500" "black" "Comfortable midsize sedan with ProPILOT Assist, zero-gravity seats, and all-wheel drive. Great value." "yes"
put_car "chevrolet_malibu_2021_001" "Chevrolet" "Malibu" "2021" "sedan" "22000" "19800" "red" "Smooth ride with a spacious interior, 8-inch touchscreen, and advanced safety features. Low mileage." "yes"
put_car "toyota_camry_2017_001" "Toyota" "Camry" "2017" "sedan" "68000" "13500" "gray" "Dependable midsize sedan with a proven track record. Higher mileage but meticulously maintained with full service records." "no"

# SUVs
put_car "ford_explorer_2020_001" "Ford" "Explorer" "2020" "suv" "42000" "27500" "blue" "Three-row SUV with EcoBoost engine, SYNC 3 infotainment, and Co-Pilot360 driver assist. Perfect for families." "yes"
put_car "jeep_grand_cherokee_2019_001" "Jeep" "Grand Cherokee" "2019" "suv" "45000" "26000" "black" "Legendary off-road capability with a luxurious interior, Uconnect system, and Quadra-Trac 4WD." "yes"
put_car "toyota_rav4_2021_001" "Toyota" "RAV4" "2021" "suv" "25000" "28500" "white" "Compact SUV with all-wheel drive, Toyota Safety Sense 2.0, and excellent cargo space. One owner." "yes"
put_car "honda_crv_2020_001" "Honda" "CR-V" "2020" "suv" "32000" "25000" "gray" "Versatile compact SUV with Honda Sensing, spacious interior, and a turbocharged engine. Family friendly." "yes"
put_car "chevrolet_tahoe_2018_001" "Chevrolet" "Tahoe" "2018" "suv" "58000" "29000" "white" "Full-size SUV with seating for up to 8, powerful V8 engine, and a massive cargo area. Great for road trips." "yes"
put_car "subaru_outback_2021_001" "Subaru" "Outback" "2021" "suv" "28000" "26500" "green" "All-weather capable with standard symmetrical AWD, EyeSight safety, and rugged ground clearance." "no"

# Minivans
put_car "honda_odyssey_2021_001" "Honda" "Odyssey" "2021" "minivan" "35000" "32000" "white" "Premium family hauler with leather seats, rear entertainment system, Magic Slide seats, and Honda Sensing." "yes"
put_car "toyota_sienna_2019_001" "Toyota" "Sienna" "2019" "minivan" "48000" "28500" "silver" "Spacious minivan with all-wheel drive, dual power sliding doors, and an entertainment system for rear passengers." "yes"
put_car "chrysler_pacifica_2020_001" "Chrysler" "Pacifica" "2020" "minivan" "40000" "27000" "red" "Stow n Go seating, Uconnect theater system, and 360-degree surround view camera. Great for large families." "yes"
put_car "kia_carnival_2022_001" "Kia" "Carnival" "2022" "minivan" "18000" "33500" "black" "SUV-styled minivan with VIP lounge seating, dual sunroofs, and a 12.3-inch digital instrument cluster. Nearly new." "yes"

# Trucks
put_car "ford_f150_2019_001" "Ford" "F-150" "2019" "truck" "52000" "29000" "gray" "Americas best-selling truck with EcoBoost V6, towing capacity of 13000 lbs, SYNC 3, and a spray-in bedliner." "yes"
put_car "chevrolet_silverado_2020_001" "Chevrolet" "Silverado 1500" "2020" "truck" "38000" "33500" "black" "Crew cab with a Duramax diesel, advanced trailering system, and a spacious interior. Work-ready." "yes"
put_car "ram_1500_2018_001" "Ram" "1500" "2018" "truck" "61000" "25000" "white" "Classic styling with a HEMI V8, coil-spring rear suspension for a smooth ride, and a 12-inch Uconnect touchscreen." "yes"
put_car "toyota_tacoma_2021_001" "Toyota" "Tacoma" "2021" "truck" "30000" "31000" "red" "Midsize truck with TRD Off-Road package, crawl control, and multi-terrain select. Built for adventure." "no"
put_car "gmc_sierra_2020_001" "GMC" "Sierra 1500" "2020" "truck" "44000" "32000" "blue" "Denali trim with premium leather, MultiPro tailgate, heads-up display, and adaptive cruise control." "yes"

# Hatchbacks
put_car "volkswagen_golf_2019_001" "Volkswagen" "Golf" "2019" "hatchback" "38000" "16500" "white" "German engineering with a turbocharged engine, tight handling, and a surprisingly spacious cargo area." "yes"
put_car "mazda3_hatch_2021_001" "Mazda" "Mazda3" "2021" "hatchback" "22000" "22500" "red" "Premium feel with Skyactiv technology, Bose audio, heads-up display, and a sleek fastback design." "yes"
put_car "honda_fit_2020_001" "Honda" "Fit" "2020" "hatchback" "25000" "17000" "blue" "Ultra-practical with Magic Seat flexibility, excellent fuel economy, and a surprisingly roomy interior for its size." "yes"
put_car "subaru_impreza_2020_001" "Subaru" "Impreza" "2020" "hatchback" "33000" "18000" "gray" "Standard all-wheel drive, EyeSight safety suite, and great ground clearance for a hatchback. All-weather ready." "yes"

# Coupes
put_car "ford_mustang_2019_001" "Ford" "Mustang" "2019" "coupe" "32000" "27500" "red" "EcoBoost with 310 horsepower, SYNC 3, performance package with upgraded brakes and suspension. Head-turner." "yes"
put_car "chevrolet_camaro_2020_001" "Chevrolet" "Camaro" "2020" "coupe" "28000" "29000" "yellow" "LT1 trim with a 6.2L V8, magnetic ride control, Bose premium audio, and a head-up display. Pure muscle." "yes"
put_car "dodge_challenger_2018_001" "Dodge" "Challenger" "2018" "coupe" "40000" "26000" "black" "R/T trim with a 5.7L HEMI V8, retro styling, Uconnect 4C, and launch control. Classic American muscle." "yes"
put_car "bmw_4series_2021_001" "BMW" "4 Series" "2021" "coupe" "20000" "38000" "white" "Luxury coupe with twin-turbo inline-6, iDrive 7.0, M Sport package, and adaptive LED headlights." "no"

echo ""
echo "Done! Seeded cars into $TABLE."
