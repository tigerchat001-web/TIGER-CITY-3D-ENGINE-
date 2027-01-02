extends RefCounted
## Single source of truth for catalogue preview and placed-building visual assignment.
## Every assignment remains NOT_VERIFIED until semantic/runtime evidence is recorded.
const ASSIGNMENTS := {
  "residential": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/houses/house_bungalow.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_bungalow": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/houses/house_modern.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_cottage": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/houses/house_cottage.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_villa": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/houses/house_hip_brick.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_townhouse": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/apartments/townhouse_row.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_midrise": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/apartments/modern_midrise.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_walkup": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/apartments/walkup_brick.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_highrise": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/towers/tower_slab.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_luxury_tower": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/towers/tower_glass_balcony.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "residential_sky_garden": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/towers/tower_twin.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "commercial": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/commercial/corner_store.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "commercial_market": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/commercial/shop_row.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "commercial_retail": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/commercial/mini_mart.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "commercial_office": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/commercial/office_loft.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "mall": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/external_candidates/cc0/shopping.glb",
    "license": "CC0-1.0",
    "license_record": "assets/models/external_candidates/cc0/README.md",
    "source_url": "https://github.com/kayquer/kit-cidade-lowpoly/blob/7936e2e069c0dee5804eff67b023a3f982af415d/models/comercial/shopping.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated CC0 shopping-centre candidate replaces the visibly mismatched office tower; Godot import, visual fit, scale, placement and runtime evidence remain pending.",
  },
  "commercial_finance": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/commercial/bank.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "hotel": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/external_candidates/cc0/hotel.glb",
    "license": "CC0-1.0",
    "license_record": "assets/models/external_candidates/cc0/README.md",
    "source_url": "https://github.com/kayquer/kit-cidade-lowpoly/blob/7936e2e069c0dee5804eff67b023a3f982af415d/models/comercial/hotel.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated CC0 hotel candidate replaces the visibly mismatched office tower; Godot import, visual fit, scale, placement and runtime evidence remain pending.",
  },
  "skyscraper": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/skyscrapers/sky_deco.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "commercial_convention": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/convention_center.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part candidate model. Godot import, visual semantic fit, scale, placement and runtime evidence are pending; not production-verified."
  },
  "commercial_tech": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/technology_campus.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part candidate model. Godot import, visual semantic fit, scale, placement and runtime evidence are pending; not production-verified."
  },
  "industrial": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/industrial/factory_brick.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "industrial_warehouse": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/industrial/warehouse_steel.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "industrial_food": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/industrial/plant_food.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "industrial_textile": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/industrial/workshop_sawtooth.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "industrial_advanced": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/industrial/factory_modern.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "industrial_auto": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/industrial/factory_steel.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "industrial_refinery": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/refinery_complex.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part candidate model. Godot import, visual semantic fit, scale, placement and runtime evidence are pending; not production-verified."
  },
  "industrial_research": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/external_candidates/cc0/research_center.glb",
    "license": "CC0-1.0",
    "license_record": "assets/models/external_candidates/cc0/README.md",
    "source_url": "https://github.com/kayquer/kit-cidade-lowpoly/blob/7936e2e069c0dee5804eff67b023a3f982af415d/models/publicos/centro_pesquisa.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated CC0 research-centre candidate replaces the visibly mismatched storage yard; industrial-laboratory suitability, Godot import, scale, placement and runtime evidence remain pending.",
  },
  "park": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/park.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part park GLB authored for this catalogue entry; Godot import, scene load, visual fit, placement and save/load evidence remain required."
  },
  "park_playground": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/city_kit_cc0/parquinho.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/LOW_POLY_CITY_KIT_CC0_ASSETS.md",
    "source_url": "https://github.com/kayquer/kit-cidade-lowpoly/blob/73e2f77b60bbb6f178c13929e3661736f2b62a2b/models/mobiliario/parquinho.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated CC0 city-kit model candidate (Children's playground equipment); Godot import, scene load, visual match and catalogue placement remain pending verification."
  },
  "park_botanical": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/civic_cc0/dc-botanic-garden.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/LANDMARKS_CC0_ASSETS.md",
    "source_url": "https://github.com/alexwohlbruck/landmarks/blob/6a3a7f6d422deca54af7e26caf8a2d8adc302404/models/dc-botanic-garden.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated CC0 landmark model candidate (United States Botanic Garden, Washington DC); Godot import, scene load, visual match and catalogue placement remain pending verification."
  },
  "park_fountain": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/production_gap/park_fountain.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part fountain GLB authored for TIGER CITY; semantic visual review and runtime evidence remain required."
  },
  "stadium": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/buildings_hd/stadium.glb",
    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ASSET-LICENSE.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated stadium GLB and repository-level MIT provenance are recorded; Godot import, scene load, visual fit and thumbnail remain unverified."
  },
  "museum": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/civic_cc0/london-natural-history-museum.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/LANDMARKS_CC0_ASSETS.md",
    "source_url": "https://github.com/alexwohlbruck/landmarks/blob/6a3a7f6d422deca54af7e26caf8a2d8adc302404/models/london-natural-history-museum.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated CC0 landmark model candidate (Natural History Museum London); Godot import, scene load, visual match and catalogue placement remain pending verification."
  },
  "leisure_cinema": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/supplemental_cc0/cinema_l1_2x2_a.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/SUPPLEMENTAL_CC0_ASSETS.md",
    "source_url": "https://github.com/adrianeyre/city-builder/blob/3141c8f107e1e74415e1121d2188da8c1fb69aeb/public/explore/models/buildings/cinema_l1_2x2_a.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated cinema building from the CC0 city-builder pack; visual approval remains pending."
  },
  "leisure_aquarium": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/civic_cc0/atl-georgia-aquarium.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/LANDMARKS_CC0_ASSETS.md",
    "source_url": "https://github.com/alexwohlbruck/landmarks/blob/6a3a7f6d422deca54af7e26caf8a2d8adc302404/models/atl-georgia-aquarium.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated CC0 landmark model candidate (Georgia Aquarium, Atlanta); Godot import, scene load, visual match and catalogue placement remain pending verification."
  },
  "leisure_mountain_resort": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/mountain_resort.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part candidate model. Godot import, visual semantic fit, scale, placement and runtime evidence are pending; not production-verified."
  },
  "school": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/production_gap/school.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part school GLB authored for TIGER CITY; semantic visual review and runtime evidence remain required."
  },
  "education_secondary": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/civic/school.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated civic school GLB candidate; visual identity and runtime manifestation still require validation."
  },
  "education_college": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/civic_cc0/phl-girard-college-founders-hall.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/LANDMARKS_CC0_ASSETS.md",
    "source_url": "https://github.com/alexwohlbruck/landmarks/blob/6a3a7f6d422deca54af7e26caf8a2d8adc302404/models/phl-girard-college-founders-hall.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated CC0 landmark model candidate (Girard College Founder's Hall, Philadelphia); Godot import, scene load, visual match and catalogue placement remain pending verification."
  },
  "university": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/civic/university.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Existing catalogue GLB candidate; semantic identity and runtime manifestation still require validation."
  },
  "education_library": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/civic_cc0/atl-central-library.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/LANDMARKS_CC0_ASSETS.md",
    "source_url": "https://github.com/alexwohlbruck/landmarks/blob/6a3a7f6d422deca54af7e26caf8a2d8adc302404/models/atl-central-library.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated CC0 landmark model candidate (Atlanta Central Library); Godot import, scene load, visual match and catalogue placement remain pending verification."
  },
  "education_research": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/civic_cc0/ral-nature-research-center.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/LANDMARKS_CC0_ASSETS.md",
    "source_url": "https://github.com/alexwohlbruck/landmarks/blob/6a3a7f6d422deca54af7e26caf8a2d8adc302404/models/ral-nature-research-center.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated CC0 landmark model candidate (Nature Research Center, Raleigh); Godot import, scene load, visual match and catalogue placement remain pending verification."
  },
  "station": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/station.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part station GLB authored for this catalogue entry; Godot import, scene load, visual fit, placement and save/load evidence remain required."
  },
  "transport_bus_depot": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/supplemental_cc0/charlotte-transportation-center.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/SUPPLEMENTAL_CC0_ASSETS.md",
    "source_url": "https://github.com/alexwohlbruck/landmarks/blob/6a3a7f6d422deca54af7e26caf8a2d8adc302404/models/charlotte-transportation-center.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "CC0 bus transportation center candidate for the bus depot role; depot-specific service/parking layout remains pending visual review."
  },
  "transport_metro": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/transit_cc_by/metro-station.glb",
    "license": "CC-BY-1.0",
    "license_record": "assets/model_licenses/TRANSIT_CC_BY_1_0.md",
    "source_url": "https://loafbrr.itch.io/modular-underground-metro",
    "verification_status": "NOT_VERIFIED",
    "reason": "Metro station model by loafbrr under CC BY 1.0; source credit and technical/visual approval are recorded separately."
  },
  "transport_airport": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/aviation/buildings/bld-002.glb",

    "license": "CC0-1.0",
    "license_record": "assets/aviation/licenses/bld-002.json",
    "source_url": "https://cdn.mint.gg/owned-artifacts/7424fc83c6c2f0f10ad9250665c6c1dd2797565d843cf607911b509be5740722",
    "verification_status": "NOT_VERIFIED",
    "reason": "International passenger terminal asset; CC0-1.0 provenance is recorded in assets/aviation/manifest.json. Import and in-game fit remain unverified."
  },
  "airport": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/aviation/buildings/bld-001.glb",

    "license": "CC0-1.0",
    "license_record": "assets/aviation/licenses/bld-001.json",
    "source_url": "https://cdn.mint.gg/owned-artifacts/3ff748b22f7e8c63afecdd97421bcf81c8d9490cd3100fcbd8b06037a730db85",
    "verification_status": "NOT_VERIFIED",
    "reason": "Domestic passenger terminal asset; CC0-1.0 provenance is recorded in assets/aviation/manifest.json. Import and in-game fit remain unverified."
  },
  "harbor": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/harbor.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part harbor GLB authored for this catalogue entry; Godot import, scene load, visual fit, placement and save/load evidence remain required."
  },
  "transport_tram_depot": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/supplemental_cc0/slc-union-pacific-depot.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/SUPPLEMENTAL_CC0_ASSETS.md",
    "source_url": "https://github.com/alexwohlbruck/landmarks/blob/6a3a7f6d422deca54af7e26caf8a2d8adc302404/models/slc-union-pacific-depot.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "CC0 rail depot building candidate for the tram depot role; tram-specific fit remains pending visual review."
  },
  "transport_logistics": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/supplemental_cc0/nyc-brooklyn-army-terminal.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/SUPPLEMENTAL_CC0_ASSETS.md",
    "source_url": "https://github.com/alexwohlbruck/landmarks/blob/6a3a7f6d422deca54af7e26caf8a2d8adc302404/models/nyc-brooklyn-army-terminal.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "CC0 freight terminal building candidate for the intermodal logistics hub role; in-game freight layout remains pending visual review."
  },
  "hospital": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/production_gap/hospital.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part hospital GLB authored for TIGER CITY; semantic visual review and runtime evidence remain required."
  },
  "clinic": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/clinic.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part clinic GLB authored for this catalogue entry; Godot import, scene load, visual fit, placement and save/load evidence remain required."
  },
  "police": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/real_city/civic/police_station.glb",

    "license": "MIT",
    "license_record": "assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md",
    "source_url": "https://github.com/KunalSiyag/gridfall/tree/97a546079c6368b6bc4623ac7fd2c331dbd39ec3/models/real",
    "verification_status": "NOT_VERIFIED",
    "reason": "Connected as the canonical police-station model: upstream civic source and MIT provenance are documented in assets/model_licenses/GRIDFALL-ZONES-CIVIC-SOURCES.md. Runtime catalogue/placement appearance remains pending visual verification."
  },
  "fire_station": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/production_gap/fire_station.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part fire GLB authored for TIGER CITY; semantic visual review and runtime evidence remain required."
  },
  "public_ambulance": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/supplemental_cc0/ambulance_l1_2x2_a.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/SUPPLEMENTAL_CC0_ASSETS.md",
    "source_url": "https://github.com/adrianeyre/city-builder/blob/3141c8f107e1e74415e1121d2188da8c1fb69aeb/public/explore/models/buildings/ambulance_l1_2x2_a.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated ambulance facility building from the CC0 city-builder pack; Godot and visual approval remain pending."
  },
  "public_disaster": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/supplemental_cc0/firehq_l1_3x3_a.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/SUPPLEMENTAL_CC0_ASSETS.md",
    "source_url": "https://github.com/adrianeyre/city-builder/blob/3141c8f107e1e74415e1121d2188da8c1fb69aeb/public/explore/models/buildings/firehq_l1_3x3_a.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated fire and emergency headquarters model from the CC0 city-builder pack; disaster-response role review remains pending."
  },
  "public_courthouse": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/civic_cc0/cle-cuyahoga-county-courthouse.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/LANDMARKS_CC0_ASSETS.md",
    "source_url": "https://github.com/alexwohlbruck/landmarks/blob/6a3a7f6d422deca54af7e26caf8a2d8adc302404/models/cle-cuyahoga-county-courthouse.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated CC0 landmark model candidate (Cuyahoga County Courthouse, Cleveland); Godot import, scene load, visual match and catalogue placement remain pending verification."
  },
  "public_cityhall": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/civic_cc0/tor-city-hall.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/LANDMARKS_CC0_ASSETS.md",
    "source_url": "https://github.com/alexwohlbruck/landmarks/blob/6a3a7f6d422deca54af7e26caf8a2d8adc302404/models/tor-city-hall.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated CC0 landmark model candidate (Toronto City Hall); Godot import, scene load, visual match and catalogue placement remain pending verification."
  },
  "power": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/catalogue_verified/models/utilities/power-plant-innerscene.glb",
    "license": "CC0-1.0",
    "license_record": "assets/catalogue_verified/ASSET_CREDITS.md",
    "source_url": "https://www.innerscene.com/tools/library/3d-parts/power-plant-with-cooling-towers-5c41b0c9",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated power-plant GLB with CC0 provenance is recorded; the 17.7 MB source needs import, visual-fit and Android memory/size validation before availability."
  },
  "solar_plant": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/city_kit_cc0/usina_solar.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/LOW_POLY_CITY_KIT_CC0_ASSETS.md",
    "source_url": "https://github.com/kayquer/kit-cidade-lowpoly/blob/73e2f77b60bbb6f178c13929e3661736f2b62a2b/models/energia/usina_solar.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated CC0 city-kit model candidate (Solar power plant); Godot import, scene load, visual match and catalogue placement remain pending verification."
  },
  "wind_turbine": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/production_gap/wind_turbine.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part turbine GLB authored for TIGER CITY; semantic visual review and runtime evidence remain required."
  },
  "water": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/water.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part water GLB authored for this catalogue entry; Godot import, scene load, visual fit, placement and save/load evidence remain required."
  },
  "water_tower": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/production_gap/water_tower.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part tower GLB authored for TIGER CITY; semantic visual review and runtime evidence remain required."
  },
  "sewage_plant": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/production_gap/sewage_plant.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part sewage GLB authored for TIGER CITY; semantic visual review and runtime evidence remain required."
  },
  "waste": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/waste.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part waste GLB authored for this catalogue entry; Godot import, scene load, visual fit, placement and save/load evidence remain required."
  },
  "utilities_recycling": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/city_kit_cc0/cooperativa_reciclagem.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/LOW_POLY_CITY_KIT_CC0_ASSETS.md",
    "source_url": "https://github.com/kayquer/kit-cidade-lowpoly/blob/73e2f77b60bbb6f178c13929e3661736f2b62a2b/models/residuos/cooperativa_reciclagem.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated CC0 city-kit model candidate (Recycling cooperative facility); Godot import, scene load, visual match and catalogue placement remain pending verification."
  },
  "utilities_landfill": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/city_kit_cc0/aterro_sanitario.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/LOW_POLY_CITY_KIT_CC0_ASSETS.md",
    "source_url": "https://github.com/kayquer/kit-cidade-lowpoly/blob/73e2f77b60bbb6f178c13929e3661736f2b62a2b/models/residuos/aterro_sanitario.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated CC0 city-kit model candidate (Sanitary landfill facility); Godot import, scene load, visual match and catalogue placement remain pending verification."
  },
  "utilities_incinerator": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/supplemental_cc0/wasteplant_l1_3x3_a.glb",
    "license": "CC0-1.0",
    "license_record": "assets/model_licenses/SUPPLEMENTAL_CC0_ASSETS.md",
    "source_url": "https://github.com/adrianeyre/city-builder/blob/3141c8f107e1e74415e1121d2188da8c1fb69aeb/public/explore/models/buildings/wasteplant_l1_3x3_a.glb",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated waste-processing/waste-to-energy plant candidate for the incinerator role; exact facility identity remains pending visual review."
  },
  "port_container_terminal": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/port_container_terminal.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part port container terminal GLB authored for this catalogue entry; Godot import, scene load, visual fit, placement and save/load evidence remain required."
  },
  "port_passenger_terminal": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/port_passenger_terminal.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part port passenger terminal GLB authored for this catalogue entry; Godot import, scene load, visual fit, placement and save/load evidence remain required."
  },
  "port_shipyard": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/port_shipyard.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part port shipyard GLB authored for this catalogue entry; Godot import, scene load, visual fit, placement and save/load evidence remain required."
  },
  "port_customs": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/port_customs.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part port customs GLB authored for this catalogue entry; Godot import, scene load, visual fit, placement and save/load evidence remain required."
  },
  "port_lighthouse": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/port_lighthouse.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part port lighthouse GLB authored for this catalogue entry; Godot import, scene load, visual fit, placement and save/load evidence remain required."
  },
  "port_fish_market": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/port_fish_market.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part port fish market GLB authored for this catalogue entry; Godot import, scene load, visual fit, placement and save/load evidence remain required."
  },
  "port_coast_guard": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/port_coast_guard.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part port coast guard GLB authored for this catalogue entry; Godot import, scene load, visual fit, placement and save/load evidence remain required."
  },
  "port_fuel_depot": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/port_fuel_depot.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part candidate model. Godot import, visual semantic fit, scale, placement and runtime evidence are pending; not production-verified."
  },
  "port_marina": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/port_marina.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part candidate model. Godot import, visual semantic fit, scale, placement and runtime evidence are pending; not production-verified."
  },
  "port_crane": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/port_container_crane.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part candidate model. Godot import, visual semantic fit, scale, placement and runtime evidence are pending; not production-verified."
  },
  "port_container_yard": {
    "source_type": "glb",
    "builder": "glb",
    "source_path": "res://assets/models/catalogue_authored/port_container_yard.glb",
    "license": "Original project-authored TIGER CITY asset",
    "verification_status": "NOT_VERIFIED",
    "reason": "Dedicated multi-part candidate model. Godot import, visual semantic fit, scale, placement and runtime evidence are pending; not production-verified."
  }
}

static func get_assignment(kind: String, assignment_overrides: Dictionary = {}) -> Dictionary:
	# Optional per-call overrides provide deterministic failure injection in tests
	# without mutating the immutable production registry.
	if assignment_overrides.has(kind):
		var override_value: Variant = assignment_overrides[kind]
		if override_value is Dictionary:
			return override_value.duplicate(true)
		return {}
	if not ASSIGNMENTS.has(kind):
		return {}
	return ASSIGNMENTS[kind].duplicate(true)

static func has_assignment(kind: String) -> bool:
	return ASSIGNMENTS.has(kind)

static func catalogue_kinds() -> Array:
	return ASSIGNMENTS.keys()
