enum MaterialCategory {
  cement('Cement'),
  aggregates('Aggregates'),
  steel('Steel'),
  masonry('Masonry'),
  concrete('Concrete'),
  flooring('Flooring'),
  plumbing('Plumbing'),
  electrical('Electrical'),
  paintFinishing('Paint & Finishing'),
  waterproofing('Waterproofing'),
  interiorMaterials('Interior Materials'),
  roofing('Roofing');

  const MaterialCategory(this.label);
  final String label;
}

class MaterialItem {
  const MaterialItem({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.unit,
    this.brand = '',
    this.grade = '',
    this.specification = '',
    this.quantity = 0,
    required this.unitRate,
    this.supplier = '',
    this.priceDate = '2026-12-30',
    this.priceSource = 'Reference placeholder (edit with local quote)',
    this.wastagePercent = 5,
    this.remarks = '',
    this.isCustom = false,
  });

  final String id;
  final String name;
  final MaterialCategory category;
  final String description;
  final String unit;
  final String brand;
  final String grade;
  final String specification;
  final double quantity;
  final double unitRate;
  final String supplier;
  final String priceDate;
  final String priceSource;
  final double wastagePercent;
  final String remarks;
  final bool isCustom;

  double get totalAmount =>
      quantity * unitRate * (1 + wastagePercent.clamp(0, 100) / 100);

  MaterialItem copyWith({
    String? name,
    MaterialCategory? category,
    String? description,
    String? unit,
    String? brand,
    String? grade,
    String? specification,
    double? quantity,
    double? unitRate,
    String? supplier,
    String? priceDate,
    String? priceSource,
    double? wastagePercent,
    String? remarks,
  }) =>
      MaterialItem(
        id: id,
        name: name ?? this.name,
        category: category ?? this.category,
        description: description ?? this.description,
        unit: unit ?? this.unit,
        brand: brand ?? this.brand,
        grade: grade ?? this.grade,
        specification: specification ?? this.specification,
        quantity: quantity ?? this.quantity,
        unitRate: unitRate ?? this.unitRate,
        supplier: supplier ?? this.supplier,
        priceDate: priceDate ?? this.priceDate,
        priceSource: priceSource ?? this.priceSource,
        wastagePercent: wastagePercent ?? this.wastagePercent,
        remarks: remarks ?? this.remarks,
        isCustom: isCustom,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'description': description,
        'unit': unit,
        'brand': brand,
        'grade': grade,
        'specification': specification,
        'quantity': quantity,
        'unitRate': unitRate,
        'supplier': supplier,
        'priceDate': priceDate,
        'priceSource': priceSource,
        'wastagePercent': wastagePercent,
        'remarks': remarks,
        'isCustom': isCustom,
      };

  factory MaterialItem.fromJson(Map<String, dynamic> json) => MaterialItem(
        id: (json['id'] as String?) ?? '${DateTime.now().microsecondsSinceEpoch}',
        name: (json['name'] as String?) ?? 'Material',
        category: MaterialCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => MaterialCategory.cement,
        ),
        description: (json['description'] as String?) ?? '',
        unit: (json['unit'] as String?) ?? 'unit',
        brand: (json['brand'] as String?) ?? '',
        grade: (json['grade'] as String?) ?? '',
        specification: (json['specification'] as String?) ?? '',
        quantity: ((json['quantity'] as num?) ?? 0).toDouble(),
        unitRate: ((json['unitRate'] as num?) ?? 0).toDouble(),
        supplier: (json['supplier'] as String?) ?? '',
        priceDate: (json['priceDate'] as String?) ?? '2026-12-30',
        priceSource: (json['priceSource'] as String?) ?? 'User updated',
        wastagePercent: ((json['wastagePercent'] as num?) ?? 5).toDouble(),
        remarks: (json['remarks'] as String?) ?? '',
        isCustom: (json['isCustom'] as bool?) ?? false,
      );
}

List<MaterialItem> buildDefaultMaterialCatalog() => const [
      // A. Cement
      MaterialItem(id: 'cem_opc33', name: 'OPC 33 Grade Cement', category: MaterialCategory.cement, description: 'General plastering and low-strength masonry.', unit: 'bag (50 kg)', grade: 'IS 269 / OPC 33', unitRate: 360),
      MaterialItem(id: 'cem_opc43', name: 'OPC 43 Grade Cement', category: MaterialCategory.cement, description: 'Standard RCC and residential structural work.', unit: 'bag (50 kg)', grade: 'IS 8112 / OPC 43', unitRate: 380),
      MaterialItem(id: 'cem_opc53', name: 'OPC 53 Grade Cement', category: MaterialCategory.cement, description: 'High early-strength structural RCC.', unit: 'bag (50 kg)', grade: 'IS 12269 / OPC 53', unitRate: 400),
      MaterialItem(id: 'cem_ppc', name: 'PPC Cement', category: MaterialCategory.cement, description: 'Blended pozzolana cement for durability and finishing.', unit: 'bag (50 kg)', grade: 'IS 1489', unitRate: 375),
      MaterialItem(id: 'cem_psc', name: 'PSC Cement', category: MaterialCategory.cement, description: 'Slag cement resistant to sulphates and marine exposure.', unit: 'bag (50 kg)', grade: 'IS 455', unitRate: 385),
      MaterialItem(id: 'cem_spl', name: 'Special / White Cement', category: MaterialCategory.cement, description: 'Architectural finishes, tile grouting, and terrazzo.', unit: 'bag (50 kg)', grade: 'IS 8042', unitRate: 780),
      // B. Aggregates
      MaterialItem(id: 'agg_fine', name: 'Fine Aggregate', category: MaterialCategory.aggregates, description: 'Graded fine particles for concrete & mortar.', unit: 'cu ft', grade: 'Zone II', unitRate: 62),
      MaterialItem(id: 'agg_coarse', name: 'Coarse Aggregate (Mixed)', category: MaterialCategory.aggregates, description: 'Crushed stone for foundation and RCC.', unit: 'cu ft', grade: 'IS 383', unitRate: 48),
      MaterialItem(id: 'agg_10', name: '10 mm Aggregate', category: MaterialCategory.aggregates, description: 'Fine crushed jelly for slabs and precast elements.', unit: 'cu ft', grade: '10 mm nominal', unitRate: 52),
      MaterialItem(id: 'agg_20', name: '20 mm Aggregate', category: MaterialCategory.aggregates, description: 'Primary coarse aggregate for beams, columns & slabs.', unit: 'cu ft', grade: '20 mm nominal', unitRate: 48),
      MaterialItem(id: 'agg_40', name: '40 mm Aggregate', category: MaterialCategory.aggregates, description: 'PCC bed, mass concrete, and road sub-base.', unit: 'cu ft', grade: '40 mm nominal', unitRate: 42),
      MaterialItem(id: 'agg_msand', name: 'Manufactured Sand (M-Sand)', category: MaterialCategory.aggregates, description: 'Crushed stone sand alternative for RCC & masonry.', unit: 'cu ft', grade: 'IS 383', unitRate: 55),
      MaterialItem(id: 'agg_nsand', name: 'Natural River Sand', category: MaterialCategory.aggregates, description: 'Washed river sand for smooth plastering.', unit: 'cu ft', grade: 'Zone II/III', unitRate: 75),
      // C. Steel
      MaterialItem(id: 'stl_tmt', name: 'TMT Bars (General)', category: MaterialCategory.steel, description: 'Thermo-mechanically treated deformed bars.', unit: 'kg', grade: 'IS 1786', unitRate: 74),
      MaterialItem(id: 'stl_fe415', name: 'Fe 415 Reinforcement', category: MaterialCategory.steel, description: 'Standard mild-seismic reinforcement bars.', unit: 'kg', grade: 'Fe 415', unitRate: 70),
      MaterialItem(id: 'stl_fe500', name: 'Fe 500 TMT Bars', category: MaterialCategory.steel, description: 'Common residential & commercial reinforcement.', unit: 'kg', grade: 'Fe 500', unitRate: 74),
      MaterialItem(id: 'stl_fe500d', name: 'Fe 500D TMT Bars', category: MaterialCategory.steel, description: 'High-ductility TMT for seismic zones.', unit: 'kg', grade: 'Fe 500D', unitRate: 77),
      MaterialItem(id: 'stl_fe550', name: 'Fe 550 TMT Bars', category: MaterialCategory.steel, description: 'High-strength bars for towers and heavy loads.', unit: 'kg', grade: 'Fe 550', unitRate: 80),
      MaterialItem(id: 'stl_bind', name: 'GI Binding Wire', category: MaterialCategory.steel, description: '18-gauge annealed wire for tying rebar.', unit: 'kg', grade: '18 SWG', unitRate: 95),
      MaterialItem(id: 'stl_struct', name: 'Structural Steel (ISMB/Angles)', category: MaterialCategory.steel, description: 'Rolled steel sections for sheds and trusses.', unit: 'kg', grade: 'IS 2062 E250', unitRate: 88),
      // D. Masonry
      MaterialItem(id: 'mas_red', name: 'Red Clay Bricks', category: MaterialCategory.masonry, description: 'Kiln-burnt standard clay bricks (230×110×75 mm).', unit: 'nos', grade: 'Class A', unitRate: 9),
      MaterialItem(id: 'mas_fly', name: 'Fly Ash Bricks', category: MaterialCategory.masonry, description: 'Uniform lightweight eco bricks.', unit: 'nos', grade: 'IS 12894', unitRate: 7.5),
      MaterialItem(id: 'mas_aac', name: 'AAC Blocks (600×200×150)', category: MaterialCategory.masonry, description: 'Autoclaved aerated thermal blocks.', unit: 'nos', grade: 'IS 2185 Pt 3', unitRate: 58),
      MaterialItem(id: 'mas_conc', name: 'Concrete Blocks', category: MaterialCategory.masonry, description: 'Machine-pressed load-bearing blocks.', unit: 'nos', grade: 'IS 2185 Pt 1', unitRate: 44),
      MaterialItem(id: 'mas_hol', name: 'Hollow Concrete Blocks', category: MaterialCategory.masonry, description: 'Insulating partition & external wall blocks.', unit: 'nos', grade: '150 mm', unitRate: 40),
      MaterialItem(id: 'mas_sol', name: 'Solid Concrete Blocks', category: MaterialCategory.masonry, description: 'High-density blocks for compound walls & plinths.', unit: 'nos', grade: '150 mm', unitRate: 48),
      // E. Concrete
      MaterialItem(id: 'con_m10', name: 'M10 Concrete (1:3:6)', category: MaterialCategory.concrete, description: 'PCC leveling course and bedding.', unit: 'cu m', grade: 'M10', unitRate: 4200),
      MaterialItem(id: 'con_m15', name: 'M15 Concrete (1:2:4)', category: MaterialCategory.concrete, description: 'Non-structural PCC flooring & pathways.', unit: 'cu m', grade: 'M15', unitRate: 4650),
      MaterialItem(id: 'con_m20', name: 'M20 Concrete (1:1.5:3)', category: MaterialCategory.concrete, description: 'Standard residential RCC slabs & footings.', unit: 'cu m', grade: 'M20', unitRate: 5200),
      MaterialItem(id: 'con_m25', name: 'M25 Concrete (1:1:2)', category: MaterialCategory.concrete, description: 'Common structural RCC for beams & columns.', unit: 'cu m', grade: 'M25', unitRate: 5650),
      MaterialItem(id: 'con_m30', name: 'M30 Design Mix Concrete', category: MaterialCategory.concrete, description: 'Multi-storey structural elements.', unit: 'cu m', grade: 'M30', unitRate: 6150),
      MaterialItem(id: 'con_m35', name: 'M35 Concrete', category: MaterialCategory.concrete, description: 'Heavy commercial and marine exposure.', unit: 'cu m', grade: 'M35', unitRate: 6550),
      MaterialItem(id: 'con_m40', name: 'M40 Concrete', category: MaterialCategory.concrete, description: 'High-rise columns & infrastructure decks.', unit: 'cu m', grade: 'M40', unitRate: 7100),
      MaterialItem(id: 'con_dm', name: 'Custom Design Mix', category: MaterialCategory.concrete, description: 'Lab-validated mix per IS 10262.', unit: 'cu m', grade: 'Custom', unitRate: 6400),
      MaterialItem(id: 'con_rmc', name: 'Ready-Mix Concrete (RMC)', category: MaterialCategory.concrete, description: 'Batching-plant pumped concrete.', unit: 'cu m', grade: 'M25 RMC', unitRate: 5900),
      // F. Flooring
      MaterialItem(id: 'flr_vit', name: 'Vitrified Tiles (GVT/PGVT)', category: MaterialCategory.flooring, description: '600×600 or 800×800 mm interior flooring.', unit: 'sq ft', grade: 'Premium', unitRate: 78),
      MaterialItem(id: 'flr_cer', name: 'Ceramic Tiles', category: MaterialCategory.flooring, description: 'Bathrooms, balconies & utility walls.', unit: 'sq ft', grade: 'Standard', unitRate: 48),
      MaterialItem(id: 'flr_grn', name: 'Granite Slab', category: MaterialCategory.flooring, description: 'Staircases, kitchen platforms & foyers.', unit: 'sq ft', grade: '18 mm', unitRate: 145),
      MaterialItem(id: 'flr_mar', name: 'Marble Flooring', category: MaterialCategory.flooring, description: 'Italian / Makrana decorative stone.', unit: 'sq ft', grade: '18 mm', unitRate: 240),
      MaterialItem(id: 'flr_kot', name: 'Kota Stone', category: MaterialCategory.flooring, description: 'Durable limestone for parking & corridors.', unit: 'sq ft', grade: '20 mm', unitRate: 52),
      MaterialItem(id: 'flr_wod', name: 'Wooden / Laminate Flooring', category: MaterialCategory.flooring, description: 'Warm engineered wood for bedrooms.', unit: 'sq ft', grade: 'AC4', unitRate: 135),
      MaterialItem(id: 'flr_vin', name: 'Vinyl / SPC Flooring', category: MaterialCategory.flooring, description: 'Water-resistant click-lock flooring.', unit: 'sq ft', grade: '4 mm', unitRate: 95),
      // G. Plumbing
      MaterialItem(id: 'plm_pvc', name: 'PVC Drainage Pipes', category: MaterialCategory.plumbing, description: 'Soil, waste & rainwater drainage.', unit: 'rft', grade: 'SWR', unitRate: 95),
      MaterialItem(id: 'plm_cpvc', name: 'CPVC Hot/Cold Pipes', category: MaterialCategory.plumbing, description: 'Pressurized concealed supply lines.', unit: 'rft', grade: 'SDR 11', unitRate: 115),
      MaterialItem(id: 'plm_upvc', name: 'UPVC Supply Pipes', category: MaterialCategory.plumbing, description: 'Cold water mains & outdoor lines.', unit: 'rft', grade: 'SCH 40', unitRate: 85),
      MaterialItem(id: 'plm_hdpe', name: 'HDPE Pipes', category: MaterialCategory.plumbing, description: 'Flexible underground & agricultural lines.', unit: 'rft', grade: 'PN 10', unitRate: 78),
      MaterialItem(id: 'plm_gi', name: 'GI Pipes', category: MaterialCategory.plumbing, description: 'Heavy-duty galvanized steel mains.', unit: 'rft', grade: 'Class B', unitRate: 160),
      MaterialItem(id: 'plm_tnk', name: 'Overhead Water Tank (1000L)', category: MaterialCategory.plumbing, description: 'Triple-layer UV-stabilized storage tank.', unit: 'nos', grade: '1000 L', unitRate: 6800),
      MaterialItem(id: 'plm_vlv', name: 'Valves & Fittings Set', category: MaterialCategory.plumbing, description: 'Ball valves, NRV, elbows, and tees.', unit: 'set', grade: 'Brass/CPVC', unitRate: 1450),
      MaterialItem(id: 'plm_san', name: 'Sanitary Fittings Package', category: MaterialCategory.plumbing, description: 'WC, wash basin, mixer & shower.', unit: 'set', grade: 'Mid-range', unitRate: 16500),
      // H. Electrical
      MaterialItem(id: 'elc_wir', name: 'FR/FRLS Copper Wires', category: MaterialCategory.electrical, description: '1.5 / 2.5 sq mm concealed house wiring.', unit: 'coil (90 m)', grade: 'IS 694', unitRate: 2150),
      MaterialItem(id: 'elc_cnd', name: 'PVC Electrical Conduits', category: MaterialCategory.electrical, description: 'Concealed slab & wall conduit pipes.', unit: 'm', grade: '25 mm HMS', unitRate: 34),
      MaterialItem(id: 'elc_sw', name: 'Modular Switches', category: MaterialCategory.electrical, description: '6A / 16A flame-retardant switches.', unit: 'nos', grade: 'Modular', unitRate: 95),
      MaterialItem(id: 'elc_sck', name: 'Power Sockets', category: MaterialCategory.electrical, description: '3-pin / universal sockets with shutter.', unit: 'nos', grade: '6A/16A', unitRate: 165),
      MaterialItem(id: 'elc_db', name: 'Distribution Board (8-Way)', category: MaterialCategory.electrical, description: 'Double-door metal enclosure DB.', unit: 'nos', grade: 'IP43', unitRate: 2800),
      MaterialItem(id: 'elc_mcb', name: 'MCB Breakers', category: MaterialCategory.electrical, description: 'Miniature circuit breaker protection.', unit: 'nos', grade: 'C-Curve', unitRate: 245),
      MaterialItem(id: 'elc_rccb', name: 'RCCB (30 mA)', category: MaterialCategory.electrical, description: 'Earth-leakage shock protection breaker.', unit: 'nos', grade: '40A 30mA', unitRate: 2250),
      MaterialItem(id: 'elc_lgt', name: 'LED Lighting Fittings', category: MaterialCategory.electrical, description: 'Recessed panels, battens & warm spots.', unit: 'nos', grade: '12W–18W', unitRate: 480),
      // I. Paint & Finishing
      MaterialItem(id: 'pnt_int', name: 'Interior Emulsion', category: MaterialCategory.paintFinishing, description: 'Washable acrylic interior wall paint.', unit: 'litre', grade: 'Premium', unitRate: 380),
      MaterialItem(id: 'pnt_ext', name: 'Exterior Weather Emulsion', category: MaterialCategory.paintFinishing, description: 'UV & algae-resistant exterior coat.', unit: 'litre', grade: 'Weatherguard', unitRate: 440),
      MaterialItem(id: 'pnt_prm', name: 'Wall Primer', category: MaterialCategory.paintFinishing, description: 'Alkali-resistant base sealing coat.', unit: 'litre', grade: 'Interior/Ext', unitRate: 185),
      MaterialItem(id: 'pnt_pty', name: 'Acrylic / White Cement Putty', category: MaterialCategory.paintFinishing, description: 'Smooth wall leveling base.', unit: 'kg', grade: '2-coat', unitRate: 32),
      MaterialItem(id: 'pnt_enm', name: 'Synthetic Enamel Paint', category: MaterialCategory.paintFinishing, description: 'Gloss finish for metal gates & timber.', unit: 'litre', grade: 'Enamel', unitRate: 360),
      MaterialItem(id: 'pnt_wp', name: 'Waterproof Roof/Wall Coat', category: MaterialCategory.paintFinishing, description: 'Elastomeric crack-bridging coating.', unit: 'litre', grade: 'High-build', unitRate: 495),
      MaterialItem(id: 'pnt_tex', name: 'Texture Designer Paint', category: MaterialCategory.paintFinishing, description: 'Feature wall & exterior textured finish.', unit: 'kg', grade: 'Architectural', unitRate: 120),
      // J. Waterproofing
      MaterialItem(id: 'wp_mem', name: 'APP / SBS Waterproofing Membrane', category: MaterialCategory.waterproofing, description: 'Torch-on sheet membrane for terraces.', unit: 'sq ft', grade: '3–4 mm', unitRate: 58),
      MaterialItem(id: 'wp_chm', name: 'Chemical Liquid Coating', category: MaterialCategory.waterproofing, description: '2-component acrylic/PU coating.', unit: 'litre', grade: '2-coat', unitRate: 460),
      MaterialItem(id: 'wp_cem', name: 'Cementitious Waterproofing', category: MaterialCategory.waterproofing, description: 'Sunken slabs, toilets & water tanks.', unit: 'kg', grade: '2K slurry', unitRate: 135),
      MaterialItem(id: 'wp_slt', name: 'PU / Silicone Sealants', category: MaterialCategory.waterproofing, description: 'Expansion joints and window perimeters.', unit: 'cartridge', grade: 'Exterior', unitRate: 340),
      MaterialItem(id: 'wp_add', name: 'Integral Waterproofing Additive', category: MaterialCategory.waterproofing, description: 'Concrete & plaster admixture.', unit: 'litre', grade: 'IS 2645', unitRate: 210),
      // K. Interior Materials
      MaterialItem(id: 'int_ply', name: 'Commercial / BWP Plywood', category: MaterialCategory.interiorMaterials, description: '18 mm structural carcass boards.', unit: 'sq ft', grade: 'IS 710 BWP', unitRate: 118),
      MaterialItem(id: 'int_mdf', name: 'MDF Board (18 mm)', category: MaterialCategory.interiorMaterials, description: 'Smooth engineered panel for routing & paint.', unit: 'sq ft', grade: 'Interior', unitRate: 68),
      MaterialItem(id: 'int_hdh', name: 'HDHMR Board (18 mm)', category: MaterialCategory.interiorMaterials, description: 'Moisture-resistant high-density board.', unit: 'sq ft', grade: 'HDHMR', unitRate: 105),
      MaterialItem(id: 'int_lam', name: 'Decorative Laminate (1 mm)', category: MaterialCategory.interiorMaterials, description: 'Matte/gloss surface cladding sheets.', unit: 'sq ft', grade: '1.0 mm', unitRate: 55),
      MaterialItem(id: 'int_ven', name: 'Natural Wood Veneer', category: MaterialCategory.interiorMaterials, description: 'Teak/walnut premium architectural veneer.', unit: 'sq ft', grade: '4 mm', unitRate: 165),
      MaterialItem(id: 'int_gyp', name: 'Gypsum Boards (12.5 mm)', category: MaterialCategory.interiorMaterials, description: 'False ceiling & dry partition boards.', unit: 'sq ft', grade: 'IS 2095', unitRate: 34),
      MaterialItem(id: 'int_alu', name: 'Aluminium Profiles', category: MaterialCategory.interiorMaterials, description: 'Anodized channels for wardrobes & windows.', unit: 'kg', grade: '6063-T6', unitRate: 330),
      MaterialItem(id: 'int_gls', name: 'Toughened Glass (10 mm)', category: MaterialCategory.interiorMaterials, description: 'Partitions, shower cubicles & railings.', unit: 'sq ft', grade: '10 mm clear', unitRate: 220),
      MaterialItem(id: 'int_hw', name: 'Soft-Close Hinges & Hardware', category: MaterialCategory.interiorMaterials, description: 'Modular kitchen & wardrobe fittings.', unit: 'set', grade: 'SS 304', unitRate: 450),
      // L. Roofing
      MaterialItem(id: 'rof_rcc', name: 'RCC Slab Package', category: MaterialCategory.roofing, description: 'Composite concrete + steel + shuttering.', unit: 'sq ft', grade: 'M20/M25', unitRate: 320),
      MaterialItem(id: 'rof_mtl', name: 'Colour-Coated Metal Sheets', category: MaterialCategory.roofing, description: 'Profiled GI/PPGL industrial roofing.', unit: 'sq ft', grade: '0.5 mm', unitRate: 68),
      MaterialItem(id: 'rof_til', name: 'Mangalore / Clay Roof Tiles', category: MaterialCategory.roofing, description: 'Sloped aesthetic clay roofing tiles.', unit: 'sq ft', grade: 'Interlock', unitRate: 74),
      MaterialItem(id: 'rof_ply', name: 'Polycarbonate Sheets', category: MaterialCategory.roofing, description: 'Translucent skylights & parking canopies.', unit: 'sq ft', grade: '6 mm UV', unitRate: 115),
      MaterialItem(id: 'rof_wp', name: 'Terrace Cool-Roof Waterproofing', category: MaterialCategory.roofing, description: 'Heat-reflective terrace waterproofing layer.', unit: 'sq ft', grade: 'System', unitRate: 92),
    ];

// 15 Engineering Material Calculators
enum MaterialCalculatorType {
  cement('Cement Quantity', 'cu m (wet concrete)', 'bags (50 kg)', 'Dry vol = Wet × 1.54; Cement = (Dry × 1/SumRatio) / 0.035'),
  sand('Sand Quantity', 'cu m (wet concrete)', 'cu ft', 'Dry vol = Wet × 1.54; Sand = Dry × (s/SumRatio) × 35.3147'),
  aggregate('Aggregate Quantity', 'cu m (wet concrete)', 'cu ft', 'Dry vol = Wet × 1.54; Agg = Dry × (a/SumRatio) × 35.3147'),
  concreteVolume('Concrete Volume', 'L × W × D (ft)', 'cu m', 'Vol(cu ft) = L × W × D; cu m = cu ft / 35.3147'),
  steel('Steel Quantity', 'RCC Vol (cu m)', 'kg', 'Rebar ≈ Volume × Density(7850 kg/m³) × Steel% (default 1.0%)'),
  brick('Brick Quantity', 'L × H × T (ft)', 'nos', 'Net wall vol / (0.20×0.10×0.10 m with mortar)'),
  block('AAC Block Quantity', 'L × H × T (ft)', 'nos', 'Wall vol / (0.60×0.20×T m with 3 mm adhesive)'),
  plaster('Plaster Quantity', 'Area (sq ft)', 'bags cement', 'Wet vol = Area(m²) × 0.012 m; Dry = Wet × 1.33 (1:4 mix)'),
  paint('Paint Quantity', 'Area (sq ft)', 'litres', '2 coats ≈ Area(sq ft) / 120 litres/sq ft coverage'),
  tile('Tile Quantity', 'Area (sq ft)', 'boxes (16 sf)', 'Boxes = Area × (1 + wastage%) / 16 sq ft/box'),
  flooring('Flooring Material', 'Area (sq ft)', 'sq ft', 'Floor Area × (1 + wastage%) with sq m conversion'),
  excavation('Excavation Volume', 'L × W × D (ft)', 'cu m', 'Vol = L × W × D (ft) / 35.3147 × swell factor'),
  backfilling('Backfilling Quantity', 'Excav. Vol (cu m)', 'cu m', 'Net backfill = Excav. Vol × 0.72 compacted ratio'),
  shuttering('Shuttering Area', 'L × W × H (ft)', 'sq m', 'Slab bottom + sides = ((L×W) + 2×(L+W)×D) × 0.0929'),
  waterproofing('Waterproofing Qty', 'Area (sq ft)', 'litres', '2 coats ≈ Area(sq m) / 2.2 litres (4.5 L per 10 m²)');

  const MaterialCalculatorType(
    this.label,
    this.inputHint,
    this.resultUnit,
    this.formula,
  );
  final String label;
  final String inputHint;
  final String resultUnit;
  final String formula;
}

class MaterialCalcOutput {
  const MaterialCalcOutput({
    required this.finalQuantity,
    required this.unit,
    required this.convertedLabel,
    required this.formula,
    required this.steps,
    required this.assumptions,
  });

  final double finalQuantity;
  final String unit;
  final String convertedLabel;
  final String formula;
  final List<String> steps;
  final String assumptions;
}

MaterialCalcOutput runMaterialCalculator({
  required MaterialCalculatorType type,
  required double a, // primary dimension / volume / area
  double b = 10, // secondary dimension / width
  double c = 0.5, // depth / thickness / %
  double wastagePercent = 5,
}) {
  final x = a < 0 ? 0.0 : a;
  final y = b < 0 ? 0.0 : b;
  final z = c < 0 ? 0.0 : c;
  final wFactor = 1 + wastagePercent.clamp(0.0, 50.0) / 100.0;

  switch (type) {
    case MaterialCalculatorType.cement:
      final dry = x * 1.54;
      final bags = (dry * (1 / 5.5) / 0.035) * wFactor; // M20 1:1.5:3 default
      return MaterialCalcOutput(
        finalQuantity: bags,
        unit: 'bags (50 kg)',
        convertedLabel: '${(bags * 50).toStringAsFixed(0)} kg',
        formula: type.formula,
        steps: [
          '1. Wet concrete volume = ${x.toStringAsFixed(2)} m³',
          '2. Dry volume = ${x.toStringAsFixed(2)} × 1.54 = ${dry.toStringAsFixed(2)} m³',
          '3. M20 (1:1.5:3, sum=5.5) cement vol = ${(dry / 5.5).toStringAsFixed(3)} m³',
          '4. Bags (0.035 m³/bag) × ${wFactor.toStringAsFixed(2)} wastage = ${bags.toStringAsFixed(1)} bags',
        ],
        assumptions: 'Assumes M20 nominal mix (1:1.5:3) and 50 kg bags. Preliminary estimate only.',
      );
    case MaterialCalculatorType.sand:
      final dry = x * 1.54;
      final cum = dry * (1.5 / 5.5) * wFactor;
      final cft = cum * 35.3147;
      return MaterialCalcOutput(
        finalQuantity: cft,
        unit: 'cu ft',
        convertedLabel: '${cum.toStringAsFixed(2)} cu m',
        formula: type.formula,
        steps: [
          '1. Dry volume = ${x.toStringAsFixed(2)} × 1.54 = ${dry.toStringAsFixed(2)} m³',
          '2. Sand portion (1.5/5.5) = ${(dry * 1.5 / 5.5).toStringAsFixed(3)} m³',
          '3. With wastage (+$wastagePercent%): ${cum.toStringAsFixed(2)} m³ = ${cft.toStringAsFixed(1)} cu ft',
        ],
        assumptions: 'Assumes M20 nominal mix (1:1.5:3). Preliminary estimate only.',
      );
    case MaterialCalculatorType.aggregate:
      final dry = x * 1.54;
      final cum = dry * (3 / 5.5) * wFactor;
      final cft = cum * 35.3147;
      return MaterialCalcOutput(
        finalQuantity: cft,
        unit: 'cu ft',
        convertedLabel: '${cum.toStringAsFixed(2)} cu m',
        formula: type.formula,
        steps: [
          '1. Dry volume = ${x.toStringAsFixed(2)} × 1.54 = ${dry.toStringAsFixed(2)} m³',
          '2. Aggregate portion (3/5.5) = ${(dry * 3 / 5.5).toStringAsFixed(3)} m³',
          '3. With wastage (+$wastagePercent%): ${cum.toStringAsFixed(2)} m³ = ${cft.toStringAsFixed(1)} cu ft',
        ],
        assumptions: 'Assumes M20 nominal mix (1:1.5:3). Preliminary estimate only.',
      );
    case MaterialCalculatorType.concreteVolume:
      final cft = x * y * z * wFactor;
      final cum = cft / 35.3147;
      return MaterialCalcOutput(
        finalQuantity: cum,
        unit: 'cu m',
        convertedLabel: '${cft.toStringAsFixed(1)} cu ft',
        formula: type.formula,
        steps: [
          '1. Raw volume = $x × $y × $z = ${(x * y * z).toStringAsFixed(2)} cu ft',
          '2. With wastage (+$wastagePercent%) = ${cft.toStringAsFixed(2)} cu ft',
          '3. Converted to m³ (÷ 35.3147) = ${cum.toStringAsFixed(2)} m³',
        ],
        assumptions: 'Enter L, W, D in feet. Preliminary volume; verify bar/formwork deductions on drawings.',
      );
    case MaterialCalculatorType.steel:
      final pct = z <= 0 ? 1.0 : z;
      final kg = x * 7850 * (pct / 100) * wFactor;
      return MaterialCalcOutput(
        finalQuantity: kg,
        unit: 'kg',
        convertedLabel: '${(kg / 1000).toStringAsFixed(3)} MT',
        formula: type.formula,
        steps: [
          '1. Concrete volume = ${x.toStringAsFixed(2)} m³',
          '2. Assumed steel ratio = ${pct.toStringAsFixed(2)}% (slabs ~0.8%, beams ~1.5%, cols ~2.0%)',
          '3. Steel density 7850 kg/m³ × ${wFactor.toStringAsFixed(2)} wastage = ${kg.toStringAsFixed(1)} kg',
        ],
        assumptions: 'Thumb-rule only; structural steel MUST come from a licensed structural engineer BBS.',
      );
    case MaterialCalculatorType.brick:
      final volM3 = (x * y * z) / 35.3147;
      final nos = (volM3 / 0.002) * wFactor; // standard 200x100x100mm w/ mortar = 500/m³
      return MaterialCalcOutput(
        finalQuantity: nos,
        unit: 'nos',
        convertedLabel: '${volM3.toStringAsFixed(2)} cu m wall',
        formula: type.formula,
        steps: [
          '1. Wall volume = $x × $y × $z ft = ${volM3.toStringAsFixed(2)} m³',
          '2. Modular brick w/ mortar ≈ 500 bricks per m³',
          '3. With wastage (+$wastagePercent%) = ${nos.toStringAsFixed(0)} bricks',
        ],
        assumptions: 'Enter Length, Height, Thickness in feet (e.g. 0.75 ft = 9 in). Deduct openings.',
      );
    case MaterialCalculatorType.block:
      final tM = (z <= 0 ? 0.5 : z) * 0.3048;
      final volM3 = (x * y * (z <= 0 ? 0.5 : z)) / 35.3147;
      final blockVol = 0.60 * 0.20 * (tM <= 0 ? 0.15 : tM);
      final nos = (volM3 / blockVol) * wFactor;
      return MaterialCalcOutput(
        finalQuantity: nos,
        unit: 'nos',
        convertedLabel: '${volM3.toStringAsFixed(2)} cu m wall',
        formula: type.formula,
        steps: [
          '1. Wall volume = ${volM3.toStringAsFixed(2)} m³',
          '2. Single 600×200 mm AAC block vol = ${blockVol.toStringAsFixed(4)} m³',
          '3. With wastage (+$wastagePercent%) = ${nos.toStringAsFixed(0)} blocks',
        ],
        assumptions: 'Uses 600×200 mm block face with thin-bed adhesive. Deduct doors/windows.',
      );
    case MaterialCalculatorType.plaster:
      final areaM2 = x * 0.092903;
      final dry = areaM2 * 0.012 * 1.33; // 12 mm plaster, 1.33 dry factor
      final bags = (dry * (1 / 5) / 0.035) * wFactor; // 1:4 cement-sand mix
      return MaterialCalcOutput(
        finalQuantity: bags,
        unit: 'bags (50 kg)',
        convertedLabel: '${areaM2.toStringAsFixed(1)} sq m',
        formula: type.formula,
        steps: [
          '1. Area = $x sq ft = ${areaM2.toStringAsFixed(2)} m²',
          '2. Wet mortar (12 mm) × 1.33 dry factor = ${dry.toStringAsFixed(3)} m³',
          '3. Cement (1:4 mix, sum=5) w/ wastage = ${bags.toStringAsFixed(1)} bags',
        ],
        assumptions: '12 mm single-coat internal plaster in 1:4 ratio. Preliminary estimate.',
      );
    case MaterialCalculatorType.paint:
      final litres = (x / 120) * wFactor;
      final sqm = x * 0.092903;
      return MaterialCalcOutput(
        finalQuantity: litres,
        unit: 'litres',
        convertedLabel: '${sqm.toStringAsFixed(1)} sq m',
        formula: type.formula,
        steps: [
          '1. Paintable area = $x sq ft',
          '2. 2-coat emulsion coverage ≈ 120 sq ft/L',
          '3. With wastage (+$wastagePercent%) = ${litres.toStringAsFixed(1)} L',
        ],
        assumptions: 'Coverage varies by surface porosity, primer, and brand.',
      );
    case MaterialCalculatorType.tile:
      final netSqFt = x * wFactor;
      final boxes = netSqFt / 16.0;
      return MaterialCalcOutput(
        finalQuantity: boxes,
        unit: 'boxes (16 sf)',
        convertedLabel: '${netSqFt.toStringAsFixed(1)} sq ft total',
        formula: type.formula,
        steps: [
          '1. Floor area = $x sq ft',
          '2. With cutting wastage (+$wastagePercent%) = ${netSqFt.toStringAsFixed(1)} sq ft',
          '3. Boxes at 16 sq ft/box = ${boxes.toStringAsFixed(1)} boxes',
        ],
        assumptions: 'Round up to whole boxes when purchasing. Standard 10% cutting wastage recommended.',
      );
    case MaterialCalculatorType.flooring:
      final netSqFt = x * wFactor;
      return MaterialCalcOutput(
        finalQuantity: netSqFt,
        unit: 'sq ft',
        convertedLabel: '${(netSqFt * 0.092903).toStringAsFixed(1)} sq m',
        formula: type.formula,
        steps: [
          '1. Net room area = $x sq ft',
          '2. Including wastage (+$wastagePercent%) = ${netSqFt.toStringAsFixed(1)} sq ft',
        ],
        assumptions: 'Add skirting separately if required.',
      );
    case MaterialCalculatorType.excavation:
      final cft = x * y * z * wFactor;
      final cum = cft / 35.3147;
      return MaterialCalcOutput(
        finalQuantity: cum,
        unit: 'cu m',
        convertedLabel: '${cft.toStringAsFixed(1)} cu ft',
        formula: type.formula,
        steps: [
          '1. Pit/trench volume = $x × $y × $z ft = ${(x * y * z).toStringAsFixed(2)} cu ft',
          '2. With allowance (+$wastagePercent%) = ${cum.toStringAsFixed(2)} m³',
        ],
        assumptions: 'Verify soil strata & side-slope safety allowances on site.',
      );
    case MaterialCalculatorType.backfilling:
      final fill = x * 0.72 * wFactor;
      return MaterialCalcOutput(
        finalQuantity: fill,
        unit: 'cu m',
        convertedLabel: '${(fill * 35.3147).toStringAsFixed(1)} cu ft',
        formula: type.formula,
        steps: [
          '1. Excavated volume = ${x.toStringAsFixed(2)} m³',
          '2. Less footing/substructure (× 0.72) w/ wastage = ${fill.toStringAsFixed(2)} m³',
        ],
        assumptions: 'Approximate compacted fill ratio; deduct exact footing concrete volume.',
      );
    case MaterialCalculatorType.shuttering:
      final sqFt = (x * y) + 2 * (x + y) * z;
      final sqM = sqFt * 0.092903 * wFactor;
      return MaterialCalcOutput(
        finalQuantity: sqM,
        unit: 'sq m',
        convertedLabel: '${sqFt.toStringAsFixed(1)} sq ft',
        formula: type.formula,
        steps: [
          '1. Soffit (L×W) = ${(x * y).toStringAsFixed(1)} sq ft',
          '2. Edge sides 2×(L+W)×D = ${(2 * (x + y) * z).toStringAsFixed(1)} sq ft',
          '3. Converted to m² w/ wastage = ${sqM.toStringAsFixed(2)} m²',
        ],
        assumptions: 'Slab bottom + perimeter edges in feet. Props/staging billed separately.',
      );
    case MaterialCalculatorType.waterproofing:
      final areaM2 = x * 0.092903;
      final litres = (areaM2 / 2.2) * wFactor;
      return MaterialCalcOutput(
        finalQuantity: litres,
        unit: 'litres',
        convertedLabel: '${areaM2.toStringAsFixed(1)} sq m',
        formula: type.formula,
        steps: [
          '1. Surface area = $x sq ft = ${areaM2.toStringAsFixed(2)} m²',
          '2. 2-coat membrane/liquid @ ~2.2 m²/L w/ wastage = ${litres.toStringAsFixed(1)} L',
        ],
        assumptions: 'Check product datasheet coverage before ordering.',
      );
  }
}
