import 'dart:math' as math;

/// 22 dedicated interior design categories (Part 5).
enum InteriorCategory {
  livingRoom('Living Room', 'Sofa, TV wall, lighting & open seating', 1450, 18, 14),
  masterBedroom('Master Bedroom', 'Bed wall, wardrobe, dresser & warm light', 1350, 14, 12),
  guestBedroom('Guest Bedroom', 'Compact bed, closet & serene tones', 1200, 12, 10),
  kidsBedroom('Kids Bedroom', 'Study desk, bunk/bed & durable finishes', 1300, 12, 10),
  modularKitchen('Modular Kitchen', 'Cabinets, countertop, hardware & chimney', 2400, 12, 9),
  diningRoom('Dining Room', 'Dining table, crockery unit & pendant light', 1250, 12, 11),
  bathroom('Bathroom', 'Wet/dry tiles, vanity, shower glass & fittings', 1950, 8, 6),
  studyRoom('Study Room', 'Bookshelf, ergonomic desk & focused lighting', 1150, 10, 9),
  homeOffice('Home Office', 'Workstation, acoustic panels & storage', 1350, 11, 10),
  poojaRoom('Pooja Room', 'Carved mandir unit, backdrop & cove glow', 2100, 6, 5),
  balcony('Balcony', 'Deck tiles, vertical planter & outdoor light', 950, 12, 5),
  entranceLobby('Entrance Lobby', 'Foyer console, panelling & accent mirror', 1550, 10, 6),
  tvUnit('TV Unit', 'Floating console, fluted panel & LED strip', 1650, 12, 8),
  wardrobeDesign('Wardrobe Design', 'Floor-to-ceiling shutters, loft & organisers', 1800, 10, 8),
  falseCeiling('False Ceiling', 'Gypsum/POP drop ceiling & cove lighting', 135, 16, 12),
  staircaseInterior('Staircase Interior', 'Riser cladding, railing & step lights', 1500, 14, 8),
  luxuryApartment('Luxury Apartment Interior', 'Full-home turnkey premium styling', 2150, 36, 28),
  commercialInterior('Commercial Interior', 'Reception, cabins & signage branding', 1850, 35, 24),
  officeInterior('Office Interior', 'Workstations, meeting pods & HVAC grid', 1650, 40, 26),
  hotelInterior('Hotel Interior', 'Suite headboard, minibar & hospitality lighting', 2600, 24, 18),
  restaurantInterior('Restaurant Interior', 'Seating booths, bar counter & ambience', 2350, 34, 22),
  retailShowroom('Retail Showroom Interior', 'Display bays, track lights & cash counter', 1950, 32, 20);

  const InteriorCategory(
    this.label,
    this.subtitle,
    this.baseRatePerSqFt,
    this.defaultLengthFt,
    this.defaultWidthFt,
  );

  final String label;
  final String subtitle;
  final double baseRatePerSqFt;
  final double defaultLengthFt;
  final double defaultWidthFt;
}

/// 16 interior design styles with curated 4-color palettes (Part 6).
enum InteriorStyle {
  modern(
    label: 'Modern',
    description: 'Clean horizontal lines, clutter-free surfaces, and functional built-ins.',
    paletteHex: [0xFF2B2D42, 0xFF8D99AE, 0xFFEDF2F4, 0xFFD97706],
    materials: 'Matte laminate, engineered stone, brushed aluminium, clear glass',
    furniture: 'Low-profile sectional, sleek floating console, geometric coffee table',
    lighting: 'Recessed LED downlights, warm linear cove strips, sculptural pendant',
    flooring: 'Large-format matte vitrified tiles or seamless micro-topping',
    wallTreatment: 'Smooth matte emulsion with subtle fluted accent panel',
    budgetCategory: 'Standard–Premium',
  ),
  contemporary(
    label: 'Contemporary',
    description: 'Soft curves, layered neutrals, and current tactile material contrasts.',
    paletteHex: [0xFF3D405B, 0xFFE07A5F, 0xFFF4F1DE, 0xFF81B29A],
    materials: 'Boucle upholstery, smoked oak veneer, terrazzo, brass trim',
    furniture: 'Curved sofa, nested round tables, sculpted lounge chair',
    lighting: 'Layered track spots, opal globe pendants, indirect cove wash',
    flooring: 'Warm engineered oak or satin porcelain slabs',
    wallTreatment: 'Limewash texture paint with arched niche highlights',
    budgetCategory: 'Premium',
  ),
  minimalist(
    label: 'Minimalist',
    description: 'Restrained palette, hidden storage, calm light, and zero visual noise.',
    paletteHex: [0xFF1F2937, 0xFF9CA3AF, 0xFFF9FAFB, 0xFFD1D5DB],
    materials: 'Handleless acrylic/PU, light ash wood, matte solid surface',
    furniture: 'Box-plinth bed, slim built-in desk, flush wardrobe doors',
    lighting: 'Trimless architectural downlights, soft 3000K perimeter glow',
    flooring: 'Seamless pale concrete-look tile or light oak laminate',
    wallTreatment: 'Crisp off-white eggshell paint with shadow-gap skirting',
    budgetCategory: 'Budget–Standard',
  ),
  luxury(
    label: 'Luxury',
    description: 'Rich veined stone, champagne brass accents, velvet, and dramatic lighting.',
    paletteHex: [0xFF141824, 0xFFD4AF37, 0xFFF6F1E7, 0xFF5C4B3B],
    materials: 'Italian marble, walnut veneer, fluted bronze glass, satin brass',
    furniture: 'Tufted upholstered headboard, marble-top island, statement chairs',
    lighting: 'Crystal/brass chandelier, backlit onyx niche, warm dimmable COBs',
    flooring: 'Book-matched polished marble with brass inlay borders',
    wallTreatment: 'Wainscoting panelling, suede/silk wallpaper & mirror trims',
    budgetCategory: 'Luxury',
  ),
  classic(
    label: 'Classic',
    description: 'Timeless symmetry, tailored mouldings, warm woods, and balanced grace.',
    paletteHex: [0xFF2E2A27, 0xFFA68A64, 0xFFF5EFE6, 0xFF6B705C],
    materials: 'Solid teak/ash trim, linen drapes, polished marble, antique brass',
    furniture: 'Panelled armchair, rolled-arm sofa, carved credenza',
    lighting: 'Shaded wall sconces, classic drum chandelier, table lamps',
    flooring: 'Herringbone wood or warm beige marble tiles',
    wallTreatment: 'Box mouldings in satin cream with muted damask accent',
    budgetCategory: 'Premium',
  ),
  traditionalIndian(
    label: 'Traditional Indian',
    description: 'Warm teak craftsmanship, jali screens, brassware, and heritage textiles.',
    paletteHex: [0xFF4A1C1A, 0xFFD9A441, 0xFFF7ECD8, 0xFF2D5A43],
    materials: 'Carved teak, Kota/Jaisalmer stone, cane, brass bells & handloom fabrics',
    furniture: 'Carved diwan, wooden swing (jhoola), brass-inlaid console',
    lighting: 'Brass hanging lanterns, warm cove temple wash, niche spotlights',
    flooring: 'Athangudi/terracotta tiles or honed granite border patterns',
    wallTreatment: 'Earthy ochre/ivory emulsion with CNC wooden jali backdrop',
    budgetCategory: 'Standard–Luxury',
  ),
  scandinavian(
    label: 'Scandinavian',
    description: 'Bright daylight, pale timber, cozy knit textiles, and airy simplicity.',
    paletteHex: [0xFF334155, 0xFFCBD5E1, 0xFFFAF8F5, 0xFFA3B18A],
    materials: 'Birch/light oak, cotton-linen, matte ceramic, soft wool rugs',
    furniture: 'Tapered-leg sofa, slatted oak bed frame, open modular shelving',
    lighting: 'Paper/linen globe pendants, warm bedside reading lamps',
    flooring: 'Pale matte oak planks or light birch SPC flooring',
    wallTreatment: 'Bright chalk-white matte paint with vertical light-wood slats',
    budgetCategory: 'Budget–Standard',
  ),
  industrial(
    label: 'Industrial',
    description: 'Raw concrete, matte black steel, warm leather, and loft-style honesty.',
    paletteHex: [0xFF1C1E21, 0xFF6B7280, 0xFFB45309, 0xFFD6CFC7],
    materials: 'Exposed brick/concrete texture, MS black frames, reclaimed wood',
    furniture: 'Cognac leather sofa, steel-leg dining table, wire-mesh cabinet',
    lighting: 'Exposed Edison filament pendants, black track spotlights',
    flooring: 'Matte slate grey vitrified tiles or distressed concrete finish',
    wallTreatment: 'Cement texture paint or exposed brick-clad feature wall',
    budgetCategory: 'Standard',
  ),
  bohemian(
    label: 'Bohemian',
    description: 'Eclectic textures, indoor greenery, layered rugs, and vibrant warmth.',
    paletteHex: [0xFF7F4F24, 0xFFCB6D51, 0xFFFBF3E4, 0xFF588157],
    materials: 'Rattan, cane, macrame, terracotta, patterned kilim fabrics',
    furniture: 'Woven cane lounge chair, carved wood coffee table, floor cushions',
    lighting: 'Bamboo woven pendants, warm fairy/accent uplights',
    flooring: 'Warm oak laminate layered with patterned cotton rugs',
    wallTreatment: 'Warm cream walls with framed art gallery & terracotta arch',
    budgetCategory: 'Budget–Standard',
  ),
  rustic(
    label: 'Rustic',
    description: 'Natural stone, weathered timber beams, earthy plaster, and cabin warmth.',
    paletteHex: [0xFF3E2C23, 0xFF8C6239, 0xFFEFE6D8, 0xFF6D7A5E],
    materials: 'Rough-sawn timber, river stone cladding, wrought iron, jute',
    furniture: 'Chunky plank table, upholstered linen bench, barn-door cabinet',
    lighting: 'Wrought-iron lantern fixtures, warm grazing stone wall lights',
    flooring: 'Hand-scraped timber tiles or matte natural Kota stone',
    wallTreatment: 'Textured lime plaster with stacked-stone fireplace/TV wall',
    budgetCategory: 'Standard–Premium',
  ),
  japandi(
    label: 'Japandi',
    description: 'Calm fusion of Japanese wabi-sabi minimalism and Nordic functional warmth.',
    paletteHex: [0xFF2F2E2B, 0xFF9C8973, 0xFFF3EFE8, 0xFF6B7763],
    materials: 'White oak, bamboo slats, handmade ceramic, paper lanterns',
    furniture: 'Low platform bed, slatted bench, minimal curved-edge console',
    lighting: 'Soft shoji-diffused pendants, low warm ambient wall wash',
    flooring: 'Wide matte light-oak planks or natural limestone tile',
    wallTreatment: 'Warm sand micro-cement plaster with thin wood battens',
    budgetCategory: 'Premium',
  ),
  mediterranean(
    label: 'Mediterranean',
    description: 'Sun-washed plaster arches, coastal blues, terracotta, and breezy stone.',
    paletteHex: [0xFF1D4E89, 0xFFC86D51, 0xFFFDF8F0, 0xFF88A096],
    materials: 'Stucco plaster, hand-glazed ceramic tile, wrought iron, olive wood',
    furniture: 'Slipcovered linen seating, arched niches, rustic wood console',
    lighting: 'Textured plaster pendants, warm arched alcove uplights',
    flooring: 'Honed travertine-look tiles or warm matte terracotta',
    wallTreatment: 'Hand-trowelled chalk plaster with curved doorway arches',
    budgetCategory: 'Standard–Premium',
  ),
  artDeco(
    label: 'Art Deco',
    description: 'Bold geometric symmetry, jewel tones, lacquered shine, and brass lines.',
    paletteHex: [0xFF0F3D3E, 0xFFD4AF37, 0xFFF4EFE6, 0xFF1A1A1D],
    materials: 'Fluted glass, polished lacquer, brass inlay, velvet, dark marble',
    furniture: 'Shell-back accent chairs, geometric marble bar, lacquered sideboard',
    lighting: 'Tiered opal & brass chandelier, symmetrical wall sconces',
    flooring: 'Black-and-ivory chevron marble or patterned terrazzo',
    wallTreatment: 'Geometric brass-strip panelling over deep jewel/ivory paint',
    budgetCategory: 'Luxury',
  ),
  midCenturyModern(
    label: 'Mid-Century Modern',
    description: 'Iconic tapered wood legs, organic curves, walnut grain, and mustard pops.',
    paletteHex: [0xFF3E362E, 0xFFD99B26, 0xFFF4EFE6, 0xFF4F6D7A],
    materials: 'Walnut veneer, molded ply, matte ceramic, tweed fabric',
    furniture: 'Splayed-leg credenza, tufted low sofa, saucer dining table',
    lighting: 'Sputnik brass pendant, articulated task lamp, globe floor lamp',
    flooring: 'Warm medium-walnut wooden flooring or smooth terrazzo',
    wallTreatment: 'Crisp cream paint with walnut slatted divider wall',
    budgetCategory: 'Standard–Premium',
  ),
  modernIndian(
    label: 'Modern Indian',
    description: 'Contemporary Indian comfort blending warm teak, cane, brass & easy maintenance.',
    paletteHex: [0xFF1E3A5F, 0xFFC9A24D, 0xFFF8F3EA, 0xFF7D4E3B],
    materials: 'Teak veneer, rattan webbing, quartz countertop, matte brass pulls',
    furniture: 'Deep-seat sofa with handloom cushions, sleek mandir, smart storage bed',
    lighting: 'Profile LED strips, warm brass pendants, ceiling cove lighting',
    flooring: 'Large ivory/beige vitrified slabs with understated skirting',
    wallTreatment: 'Warm ivory emulsion with fluted wood & soft pastel accent wall',
    budgetCategory: 'Standard–Premium',
  ),
  neoclassical(
    label: 'Neoclassical',
    description: 'Grand yet restrained proportions, pale stone, crisp boiserie & bronze.',
    paletteHex: [0xFF23272E, 0xFFB08D57, 0xFFF7F5F2, 0xFF8C92AC],
    materials: 'PU wainscoting, Statuario marble look, antique bronze, silk drapery',
    furniture: 'Panelled console, symmetrical twin chairs, upholstered dining seats',
    lighting: 'Minimal ring-crystal chandelier, paired architectural sconces',
    flooring: 'Large polished light-veined marble tiles',
    wallTreatment: 'Symmetrical classical cornice & wall-frame mouldings',
    budgetCategory: 'Premium–Luxury',
  );

  const InteriorStyle({
    required this.label,
    required this.description,
    required this.paletteHex,
    required this.materials,
    required this.furniture,
    required this.lighting,
    required this.flooring,
    required this.wallTreatment,
    required this.budgetCategory,
  });

  final String label;
  final String description;
  final List<int> paletteHex; // [primary/dark, accent, base/light, secondary]
  final String materials;
  final String furniture;
  final String lighting;
  final String flooring;
  final String wallTreatment;
  final String budgetCategory;
}

/// Supported room measurement units (Part 8).
enum LengthUnit {
  ft('ft', 1.0),
  inch('in', 1.0 / 12.0),
  m('m', 3.280839895),
  mm('mm', 0.003280839895);

  const LengthUnit(this.symbol, this.toFeet);
  final String symbol;
  final double toFeet;
}

class RoomDimensionInput {
  const RoomDimensionInput({
    required this.length,
    required this.width,
    required this.height,
    required this.unit,
    this.doorWidth = 3.0,
    this.doorHeight = 7.0,
    this.doorCount = 1,
    this.windowWidth = 4.0,
    this.windowHeight = 4.0,
    this.windowCount = 1,
    this.extraOpeningSqFt = 0,
    this.wastagePercent = 10,
    this.includeCeilingPaint = true,
  });

  final double length;
  final double width;
  final double height;
  final LengthUnit unit;
  final double doorWidth;
  final double doorHeight;
  final int doorCount;
  final double windowWidth;
  final double windowHeight;
  final int windowCount;
  final double extraOpeningSqFt;
  final double wastagePercent;
  final bool includeCeilingPaint;
}

class RoomDimensionResult {
  const RoomDimensionResult({
    required this.lengthFt,
    required this.widthFt,
    required this.heightFt,
    required this.floorAreaSqFt,
    required this.ceilingAreaSqFt,
    required this.grossWallAreaSqFt,
    required this.openingsAreaSqFt,
    required this.netWallAreaSqFt,
    required this.skirtingLengthFt,
    required this.paintableAreaSqFt,
    required this.flooringQtySqFt,
    required this.tileBoxes16SqFt,
    required this.ceilingQtySqFt,
    required this.formulas,
    required this.steps,
  });

  final double lengthFt;
  final double widthFt;
  final double heightFt;
  final double floorAreaSqFt;
  final double ceilingAreaSqFt;
  final double grossWallAreaSqFt;
  final double openingsAreaSqFt;
  final double netWallAreaSqFt;
  final double skirtingLengthFt;
  final double paintableAreaSqFt;
  final double flooringQtySqFt;
  final int tileBoxes16SqFt;
  final double ceilingQtySqFt;
  final List<String> formulas;
  final List<String> steps;

  double get floorAreaSqM => floorAreaSqFt * 0.09290304;
  double get ceilingAreaSqM => ceilingAreaSqFt * 0.09290304;
  double get paintableAreaSqM => paintableAreaSqFt * 0.09290304;
  double get flooringQtySqM => flooringQtySqFt * 0.09290304;
}

RoomDimensionResult computeDetailedRoomDimensions(RoomDimensionInput input) {
  final l = math.max(0.0, input.length) * input.unit.toFeet;
  final w = math.max(0.0, input.width) * input.unit.toFeet;
  final h = math.max(0.0, input.height) * input.unit.toFeet;
  final dW = math.max(0.0, input.doorWidth) * input.unit.toFeet;
  final dH = math.max(0.0, input.doorHeight) * input.unit.toFeet;
  final winW = math.max(0.0, input.windowWidth) * input.unit.toFeet;
  final winH = math.max(0.0, input.windowHeight) * input.unit.toFeet;
  final dCnt = math.max(0, input.doorCount);
  final winCnt = math.max(0, input.windowCount);

  final floorArea = l * w;
  final ceilingArea = floorArea;
  final perimeter = 2 * (l + w);
  final grossWall = perimeter * h;
  final doorArea = dW * dH * dCnt;
  final windowArea = winW * winH * winCnt;
  final openings = doorArea + windowArea + math.max(0.0, input.extraOpeningSqFt);
  final netWall = math.max(0.0, grossWall - openings);
  final skirting = math.max(0.0, perimeter - dW * dCnt);
  final paintable = netWall + (input.includeCeilingPaint ? ceilingArea : 0.0);
  final wasteMult = 1.0 + math.max(0.0, input.wastagePercent) / 100.0;
  final flooringQty = floorArea * wasteMult;
  final ceilingQty = ceilingArea * wasteMult;
  final tileBoxes = flooringQty <= 0 ? 0 : (flooringQty / 16.0).ceil();

  return RoomDimensionResult(
    lengthFt: l,
    widthFt: w,
    heightFt: h,
    floorAreaSqFt: floorArea,
    ceilingAreaSqFt: ceilingArea,
    grossWallAreaSqFt: grossWall,
    openingsAreaSqFt: openings,
    netWallAreaSqFt: netWall,
    skirtingLengthFt: skirting,
    paintableAreaSqFt: paintable,
    flooringQtySqFt: flooringQty,
    tileBoxes16SqFt: tileBoxes,
    ceilingQtySqFt: ceilingQty,
    formulas: const [
      'Floor / Ceiling Area = L × W',
      'Gross Wall Area = 2 × (L + W) × H',
      'Net Wall Area = Gross Wall − (Doors + Windows + Extra Openings)',
      'Skirting Length = 2 × (L + W) − (Door Width × Door Count)',
      'Flooring / Ceiling Qty = Area × (1 + Wastage% / 100)',
    ],
    steps: [
      'Converted to ft: L=${l.toStringAsFixed(2)}, W=${w.toStringAsFixed(2)}, H=${h.toStringAsFixed(2)} (from ${input.unit.symbol})',
      'Floor = ${floorArea.toStringAsFixed(2)} sq ft (${(floorArea * 0.09290304).toStringAsFixed(2)} sq m)',
      'Gross wall = ${grossWall.toStringAsFixed(2)} sq ft − Openings ${openings.toStringAsFixed(2)} sq ft = ${netWall.toStringAsFixed(2)} sq ft',
      'Paintable (${input.includeCeilingPaint ? "incl." : "excl."} ceiling) = ${paintable.toStringAsFixed(2)} sq ft',
      'Flooring incl. ${input.wastagePercent.toStringAsFixed(1)}% waste = ${flooringQty.toStringAsFixed(2)} sq ft (~$tileBoxes boxes @ 16 sq ft/box)',
    ],
  );
}

/// 6 Interior Material DB categories (48 items total — Part 9).
enum InteriorMaterialCategory {
  flooring('Flooring'),
  wallFinishing('Wall Finishing'),
  ceiling('Ceiling'),
  furniture('Furniture'),
  kitchen('Kitchen'),
  lighting('Lighting');

  const InteriorMaterialCategory(this.label);
  final String label;
}

class InteriorMaterialItem {
  const InteriorMaterialItem({
    required this.id,
    required this.name,
    required this.category,
    required this.specification,
    required this.brand,
    required this.grade,
    required this.unit,
    required this.quantity,
    required this.rateInr,
    required this.supplier,
    required this.wastagePercent,
    this.remarks = '',
    this.isCustom = false,
  });

  final String id;
  final String name;
  final InteriorMaterialCategory category;
  final String specification;
  final String brand;
  final String grade;
  final String unit;
  final double quantity;
  final double rateInr;
  final String supplier;
  final double wastagePercent;
  final String remarks;
  final bool isCustom;

  double get totalAmount => quantity * rateInr * (1 + wastagePercent / 100);

  InteriorMaterialItem copyWith({
    String? name,
    String? specification,
    String? brand,
    String? grade,
    String? unit,
    double? quantity,
    double? rateInr,
    String? supplier,
    double? wastagePercent,
    String? remarks,
  }) =>
      InteriorMaterialItem(
        id: id,
        name: name ?? this.name,
        category: category,
        specification: specification ?? this.specification,
        brand: brand ?? this.brand,
        grade: grade ?? this.grade,
        unit: unit ?? this.unit,
        quantity: quantity ?? this.quantity,
        rateInr: rateInr ?? this.rateInr,
        supplier: supplier ?? this.supplier,
        wastagePercent: wastagePercent ?? this.wastagePercent,
        remarks: remarks ?? this.remarks,
        isCustom: isCustom,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'specification': specification,
        'brand': brand,
        'grade': grade,
        'unit': unit,
        'quantity': quantity,
        'rateInr': rateInr,
        'supplier': supplier,
        'wastagePercent': wastagePercent,
        'remarks': remarks,
        'isCustom': isCustom,
      };

  factory InteriorMaterialItem.fromJson(Map<String, dynamic> json) =>
      InteriorMaterialItem(
        id: (json['id'] as String?) ?? 'im-0',
        name: (json['name'] as String?) ?? 'Material',
        category: InteriorMaterialCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => InteriorMaterialCategory.flooring,
        ),
        specification: (json['specification'] as String?) ?? '',
        brand: (json['brand'] as String?) ?? 'Editable Brand',
        grade: (json['grade'] as String?) ?? 'Standard',
        unit: (json['unit'] as String?) ?? 'sq ft',
        quantity: ((json['quantity'] as num?) ?? 100).toDouble(),
        rateInr: ((json['rateInr'] as num?) ?? 0).toDouble(),
        supplier: (json['supplier'] as String?) ?? 'Local Vendor Quote',
        wastagePercent: ((json['wastagePercent'] as num?) ?? 5).toDouble(),
        remarks: (json['remarks'] as String?) ?? '',
        isCustom: (json['isCustom'] as bool?) ?? false,
      );
}

List<InteriorMaterialItem> buildDefaultInteriorMaterials() => const [
      // Flooring (8)
      InteriorMaterialItem(id: 'if-1', name: 'Vitrified Tiles', category: InteriorMaterialCategory.flooring, specification: '600×1200mm matte/glazed', brand: 'Edit brand', grade: 'GVT', unit: 'sq ft', quantity: 250, rateInr: 95, supplier: 'Editable quote', wastagePercent: 10, remarks: 'Reference rate; confirm locally'),
      InteriorMaterialItem(id: 'if-2', name: 'Ceramic Tiles', category: InteriorMaterialCategory.flooring, specification: '300×600mm anti-skid', brand: 'Edit brand', grade: 'Standard', unit: 'sq ft', quantity: 100, rateInr: 65, supplier: 'Editable quote', wastagePercent: 10),
      InteriorMaterialItem(id: 'if-3', name: 'Marble', category: InteriorMaterialCategory.flooring, specification: '18mm polished slab', brand: 'Natural stone', grade: 'Premium', unit: 'sq ft', quantity: 250, rateInr: 340, supplier: 'Stone yard', wastagePercent: 12),
      InteriorMaterialItem(id: 'if-4', name: 'Granite', category: InteriorMaterialCategory.flooring, specification: '18mm flamed/polished', brand: 'Natural stone', grade: 'Heavy-duty', unit: 'sq ft', quantity: 120, rateInr: 220, supplier: 'Stone yard', wastagePercent: 10),
      InteriorMaterialItem(id: 'if-5', name: 'Wooden Flooring', category: InteriorMaterialCategory.flooring, specification: '12mm engineered oak', brand: 'Edit brand', grade: 'AC4+', unit: 'sq ft', quantity: 180, rateInr: 290, supplier: 'Flooring dealer', wastagePercent: 8),
      InteriorMaterialItem(id: 'if-6', name: 'Vinyl Flooring', category: InteriorMaterialCategory.flooring, specification: '3mm LVT click/glue', brand: 'Edit brand', grade: 'Commercial', unit: 'sq ft', quantity: 200, rateInr: 110, supplier: 'Flooring dealer', wastagePercent: 7),
      InteriorMaterialItem(id: 'if-7', name: 'SPC Flooring', category: InteriorMaterialCategory.flooring, specification: '5mm stone-polymer core', brand: 'Edit brand', grade: 'Waterproof', unit: 'sq ft', quantity: 220, rateInr: 165, supplier: 'Flooring dealer', wastagePercent: 8),
      InteriorMaterialItem(id: 'if-8', name: 'Laminate Flooring', category: InteriorMaterialCategory.flooring, specification: '8mm HDF click-lock', brand: 'Edit brand', grade: 'AC4', unit: 'sq ft', quantity: 180, rateInr: 135, supplier: 'Flooring dealer', wastagePercent: 8),
      // Wall Finishing (7)
      InteriorMaterialItem(id: 'iw-1', name: 'Interior Paint (Emulsion)', category: InteriorMaterialCategory.wallFinishing, specification: '2 coats + putty + primer', brand: 'Edit brand', grade: 'Washable', unit: 'sq ft', quantity: 550, rateInr: 38, supplier: 'Paint dealer', wastagePercent: 5),
      InteriorMaterialItem(id: 'iw-2', name: 'Wallpaper', category: InteriorMaterialCategory.wallFinishing, specification: 'Non-woven vinyl roll', brand: 'Edit brand', grade: 'Washable', unit: 'sq ft', quantity: 120, rateInr: 85, supplier: 'Decor store', wastagePercent: 10),
      InteriorMaterialItem(id: 'iw-3', name: 'Decorative Panels', category: InteriorMaterialCategory.wallFinishing, specification: 'Fluted charcoal/WPC louver', brand: 'Edit brand', grade: 'Interior', unit: 'sq ft', quantity: 90, rateInr: 210, supplier: 'Panel dealer', wastagePercent: 8),
      InteriorMaterialItem(id: 'iw-4', name: 'Textured Paint', category: InteriorMaterialCategory.wallFinishing, specification: 'Limewash/metallic trowel', brand: 'Edit brand', grade: 'Accent', unit: 'sq ft', quantity: 140, rateInr: 115, supplier: 'Applicator', wastagePercent: 6),
      InteriorMaterialItem(id: 'iw-5', name: 'Stone Cladding', category: InteriorMaterialCategory.wallFinishing, specification: '12–15mm natural slate', brand: 'Natural stone', grade: 'Exterior/Int', unit: 'sq ft', quantity: 100, rateInr: 260, supplier: 'Stone yard', wastagePercent: 10),
      InteriorMaterialItem(id: 'iw-6', name: 'Wooden Cladding', category: InteriorMaterialCategory.wallFinishing, specification: 'Veneer on 12mm ply battens', brand: 'Edit brand', grade: 'Premium', unit: 'sq ft', quantity: 100, rateInr: 320, supplier: 'Timber yard', wastagePercent: 8),
      InteriorMaterialItem(id: 'iw-7', name: 'Wall Tiles', category: InteriorMaterialCategory.wallFinishing, specification: '300×600mm glossy/matte', brand: 'Edit brand', grade: 'Ceramic', unit: 'sq ft', quantity: 220, rateInr: 80, supplier: 'Tile dealer', wastagePercent: 10),
      // Ceiling (7)
      InteriorMaterialItem(id: 'ic-1', name: 'Gypsum Board', category: InteriorMaterialCategory.ceiling, specification: '12.5mm tapered board', brand: 'Edit brand', grade: 'Standard', unit: 'sq ft', quantity: 250, rateInr: 95, supplier: 'Ceiling vendor', wastagePercent: 8),
      InteriorMaterialItem(id: 'ic-2', name: 'POP Ceiling', category: InteriorMaterialCategory.ceiling, specification: 'Cast plaster on GI frame', brand: 'Local craft', grade: 'Artisan', unit: 'sq ft', quantity: 250, rateInr: 110, supplier: 'Local contractor', wastagePercent: 5),
      InteriorMaterialItem(id: 'ic-3', name: 'PVC Ceiling', category: InteriorMaterialCategory.ceiling, specification: '8mm interlocking panel', brand: 'Edit brand', grade: 'Moisture-proof', unit: 'sq ft', quantity: 150, rateInr: 90, supplier: 'Panel dealer', wastagePercent: 8),
      InteriorMaterialItem(id: 'ic-4', name: 'Metal Ceiling', category: InteriorMaterialCategory.ceiling, specification: 'Powder-coated baffle/tile', brand: 'Edit brand', grade: 'Commercial', unit: 'sq ft', quantity: 200, rateInr: 210, supplier: 'Acoustic vendor', wastagePercent: 5),
      InteriorMaterialItem(id: 'ic-5', name: 'Wooden Ceiling', category: InteriorMaterialCategory.ceiling, specification: 'WPC/pine slatted soffit', brand: 'Edit brand', grade: 'Premium', unit: 'sq ft', quantity: 120, rateInr: 340, supplier: 'Timber yard', wastagePercent: 8),
      InteriorMaterialItem(id: 'ic-6', name: 'Cove Lighting Profile', category: InteriorMaterialCategory.ceiling, specification: 'Alu channel + warm strip', brand: 'Edit brand', grade: 'IP20 12W/m', unit: 'rft', quantity: 60, rateInr: 185, supplier: 'Lighting shop', wastagePercent: 6),
      InteriorMaterialItem(id: 'ic-7', name: 'False Ceiling Framing', category: InteriorMaterialCategory.ceiling, specification: 'GI perimeter & cross-T', brand: 'Edit brand', grade: '0.5mm GI', unit: 'sq ft', quantity: 250, rateInr: 42, supplier: 'Hardware', wastagePercent: 7),
      // Furniture (10)
      InteriorMaterialItem(id: 'ifu-1', name: 'Plywood (BWP/MR)', category: InteriorMaterialCategory.furniture, specification: '18mm calibrated sheet', brand: 'Edit brand', grade: 'IS 710/303', unit: 'sq ft', quantity: 160, rateInr: 118, supplier: 'Ply depot', wastagePercent: 10),
      InteriorMaterialItem(id: 'ifu-2', name: 'MDF Board', category: InteriorMaterialCategory.furniture, specification: '18mm interior/exterior', brand: 'Edit brand', grade: 'E1/E2', unit: 'sq ft', quantity: 120, rateInr: 72, supplier: 'Ply depot', wastagePercent: 8),
      InteriorMaterialItem(id: 'ifu-3', name: 'HDHMR Board', category: InteriorMaterialCategory.furniture, specification: '18mm high-density moisture', brand: 'Edit brand', grade: 'HDHMR', unit: 'sq ft', quantity: 140, rateInr: 96, supplier: 'Ply depot', wastagePercent: 8),
      InteriorMaterialItem(id: 'ifu-4', name: 'Particle Board', category: InteriorMaterialCategory.furniture, specification: '18mm pre-laminated', brand: 'Edit brand', grade: 'Economy', unit: 'sq ft', quantity: 120, rateInr: 58, supplier: 'Modular vendor', wastagePercent: 8),
      InteriorMaterialItem(id: 'ifu-5', name: 'Solid Wood', category: InteriorMaterialCategory.furniture, specification: 'Seasoned teak/ash section', brand: 'Timber', grade: 'CP/Teak', unit: 'cu ft', quantity: 12, rateInr: 3200, supplier: 'Sawmill', wastagePercent: 12),
      InteriorMaterialItem(id: 'ifu-6', name: 'Laminates', category: InteriorMaterialCategory.furniture, specification: '1mm matte/gloss sheet', brand: 'Edit brand', grade: '1.0mm HPL', unit: 'sq ft', quantity: 160, rateInr: 54, supplier: 'Laminate shop', wastagePercent: 10),
      InteriorMaterialItem(id: 'ifu-7', name: 'Veneer', category: InteriorMaterialCategory.furniture, specification: '4mm natural walnut/teak', brand: 'Edit brand', grade: 'Natural', unit: 'sq ft', quantity: 96, rateInr: 145, supplier: 'Veneer studio', wastagePercent: 10),
      InteriorMaterialItem(id: 'ifu-8', name: 'Acrylic Sheet', category: InteriorMaterialCategory.furniture, specification: '1.5mm high-gloss shutter', brand: 'Edit brand', grade: 'Anti-scratch', unit: 'sq ft', quantity: 80, rateInr: 195, supplier: 'Modular vendor', wastagePercent: 8),
      InteriorMaterialItem(id: 'ifu-9', name: 'Toughened Glass', category: InteriorMaterialCategory.furniture, specification: '8–12mm clear/fluted', brand: 'Edit brand', grade: 'Tempered', unit: 'sq ft', quantity: 60, rateInr: 225, supplier: 'Glass fabricator', wastagePercent: 6),
      InteriorMaterialItem(id: 'ifu-10', name: 'Aluminium Profiles', category: InteriorMaterialCategory.furniture, specification: 'Anodised slim shutter frame', brand: 'Edit brand', grade: 'Matte Black', unit: 'rft', quantity: 80, rateInr: 190, supplier: 'Hardware', wastagePercent: 6),
      // Kitchen (8)
      InteriorMaterialItem(id: 'ik-1', name: 'Modular Cabinets', category: InteriorMaterialCategory.kitchen, specification: 'BWP carcass + PU/acrylic', brand: 'Edit brand', grade: 'Modular', unit: 'sq ft', quantity: 85, rateInr: 1950, supplier: 'Kitchen studio', wastagePercent: 5),
      InteriorMaterialItem(id: 'ik-2', name: 'Countertops (Quartz)', category: InteriorMaterialCategory.kitchen, specification: '20mm engineered quartz', brand: 'Edit brand', grade: 'Stain-proof', unit: 'sq ft', quantity: 36, rateInr: 480, supplier: 'Stone yard', wastagePercent: 8),
      InteriorMaterialItem(id: 'ik-3', name: 'Backsplash Tiles', category: InteriorMaterialCategory.kitchen, specification: 'Subway/fluted glazed tile', brand: 'Edit brand', grade: 'Ceramic', unit: 'sq ft', quantity: 42, rateInr: 120, supplier: 'Tile dealer', wastagePercent: 10),
      InteriorMaterialItem(id: 'ik-4', name: 'Kitchen Accessories', category: InteriorMaterialCategory.kitchen, specification: 'Tandem drawers & pantry pull-out', brand: 'Edit brand', grade: 'SS 304', unit: 'set', quantity: 1, rateInr: 48000, supplier: 'Hardware', wastagePercent: 0),
      InteriorMaterialItem(id: 'ik-5', name: 'Soft-Close Hardware', category: InteriorMaterialCategory.kitchen, specification: 'Hinges, channels & lift-ups', brand: 'Edit brand', grade: 'Soft-close', unit: 'set', quantity: 1, rateInr: 26000, supplier: 'Hardware', wastagePercent: 0),
      InteriorMaterialItem(id: 'ik-6', name: 'Kitchen Sink', category: InteriorMaterialCategory.kitchen, specification: 'SS 304 / quartz single bowl', brand: 'Edit brand', grade: 'Sound-deadened', unit: 'nos', quantity: 1, rateInr: 12500, supplier: 'Sanitary dealer', wastagePercent: 0),
      InteriorMaterialItem(id: 'ik-7', name: 'Chimney Hood', category: InteriorMaterialCategory.kitchen, specification: '60/90cm auto-clean baffle', brand: 'Edit brand', grade: '1200 m³/hr', unit: 'nos', quantity: 1, rateInr: 18500, supplier: 'Appliance dealer', wastagePercent: 0),
      InteriorMaterialItem(id: 'ik-8', name: 'Corner Storage System', category: InteriorMaterialCategory.kitchen, specification: 'Magic corner / LeMans unit', brand: 'Edit brand', grade: 'SS/Powder coat', unit: 'nos', quantity: 1, rateInr: 22000, supplier: 'Hardware', wastagePercent: 0),
      // Lighting (8)
      InteriorMaterialItem(id: 'il-1', name: 'LED Panels', category: InteriorMaterialCategory.lighting, specification: '12–18W slim recessed', brand: 'Edit brand', grade: '3000K/4000K', unit: 'nos', quantity: 8, rateInr: 550, supplier: 'Lighting shop', wastagePercent: 0),
      InteriorMaterialItem(id: 'il-2', name: 'Spotlights', category: InteriorMaterialCategory.lighting, specification: '7W tiltable accent spot', brand: 'Edit brand', grade: 'CRI 90+', unit: 'nos', quantity: 6, rateInr: 680, supplier: 'Lighting shop', wastagePercent: 0),
      InteriorMaterialItem(id: 'il-3', name: 'COB Lights', category: InteriorMaterialCategory.lighting, specification: '10W deep anti-glare COB', brand: 'Edit brand', grade: 'CRI 90+', unit: 'nos', quantity: 6, rateInr: 1150, supplier: 'Lighting shop', wastagePercent: 0),
      InteriorMaterialItem(id: 'il-4', name: 'Strip Lights', category: InteriorMaterialCategory.lighting, specification: '24V LED tape + driver', brand: 'Edit brand', grade: 'IP20/IP65', unit: 'rft', quantity: 40, rateInr: 130, supplier: 'Lighting shop', wastagePercent: 5),
      InteriorMaterialItem(id: 'il-5', name: 'Pendant Lights', category: InteriorMaterialCategory.lighting, specification: 'Dining/island hanging fixture', brand: 'Edit brand', grade: 'Decorative', unit: 'nos', quantity: 2, rateInr: 4200, supplier: 'Lighting studio', wastagePercent: 0),
      InteriorMaterialItem(id: 'il-6', name: 'Chandeliers', category: InteriorMaterialCategory.lighting, specification: 'Statement multi-tier LED', brand: 'Edit brand', grade: 'Luxury', unit: 'nos', quantity: 1, rateInr: 18500, supplier: 'Lighting studio', wastagePercent: 0),
      InteriorMaterialItem(id: 'il-7', name: 'Profile Lights', category: InteriorMaterialCategory.lighting, specification: 'Recessed linear Alu diffuser', brand: 'Edit brand', grade: 'Architectural', unit: 'rft', quantity: 24, rateInr: 340, supplier: 'Lighting shop', wastagePercent: 5),
      InteriorMaterialItem(id: 'il-8', name: 'Wall Lights', category: InteriorMaterialCategory.lighting, specification: 'Up-down brass/fabric sconce', brand: 'Edit brand', grade: 'Decorative', unit: 'nos', quantity: 4, rateInr: 2200, supplier: 'Lighting studio', wastagePercent: 0),
    ];

/// 4 budget tiers (Part 10).
enum InteriorBudgetTier {
  budget('Budget', 0.78, 'Economy finishes, standard laminates & modular essentials'),
  standard('Standard', 1.00, 'Balanced BWP ply, branded emulsion & quality lighting'),
  premium('Premium', 1.38, 'Veneer/acrylic, quartz, COB lighting & soft-close hardware'),
  luxury('Luxury', 1.92, 'Natural marble, bespoke brass, designer fixtures & artisan panelling');

  const InteriorBudgetTier(this.label, this.defaultMultiplier, this.summary);
  final String label;
  final double defaultMultiplier;
  final String summary;
}

/// 16 distinct interior cost buckets (Part 10).
enum InteriorCostBucket {
  civilWork('Civil Work', 0.055),
  flooring('Flooring', 0.095),
  wallFinishing('Wall Finishing', 0.060),
  ceiling('Ceiling', 0.070),
  carpentry('Carpentry', 0.145),
  modularKitchen('Modular Kitchen', 0.090),
  furniture('Furniture', 0.130),
  electrical('Electrical', 0.050),
  lighting('Lighting', 0.045),
  plumbing('Plumbing', 0.035),
  glassAluminium('Glass & Aluminium', 0.045),
  painting('Painting', 0.045),
  decoration('Decoration', 0.035),
  labour('Labour', 0.060),
  transportation('Transportation', 0.020),
  otherExpenses('Other Expenses', 0.020);

  const InteriorCostBucket(this.label, this.defaultShare);
  final String label;
  final double defaultShare;
}

class InteriorCostBreakdown {
  const InteriorCostBreakdown({
    required this.tier,
    required this.areaSqFt,
    required this.bucketAmounts,
    required this.materialCost,
    required this.labourCost,
    required this.equipmentInstallationCost,
    required this.wastageCost,
    required this.taxAmount,
    required this.totalProjectCost,
  });

  final InteriorBudgetTier tier;
  final double areaSqFt;
  final Map<InteriorCostBucket, double> bucketAmounts;
  final double materialCost;
  final double labourCost;
  final double equipmentInstallationCost;
  final double wastageCost;
  final double taxAmount;
  final double totalProjectCost;
}

InteriorCostBreakdown computeInteriorCostBreakdown({
  required InteriorCategory category,
  required double areaSqFt,
  required InteriorBudgetTier tier,
  double? customBaseRatePerSqFt,
  double tierMultiplierOverride = -1,
  double wastagePercent = 7,
  double taxPercent = 18,
  double labourShareOverride = 0.22,
  double installShareOverride = 0.10,
}) {
  final effectiveArea = math.max(1.0, areaSqFt);
  final baseRate = customBaseRatePerSqFt ?? category.baseRatePerSqFt;
  final multiplier =
      tierMultiplierOverride > 0 ? tierMultiplierOverride : tier.defaultMultiplier;
  final rawBase = effectiveArea * baseRate * multiplier;

  final buckets = <InteriorCostBucket, double>{
    for (final b in InteriorCostBucket.values) b: rawBase * b.defaultShare,
  };

  final wastage = rawBase * (math.max(0.0, wastagePercent) / 100.0);
  final preTax = rawBase + wastage;
  final tax = preTax * (math.max(0.0, taxPercent) / 100.0);
  final total = preTax + tax;

  final clampedLab = labourShareOverride.clamp(0.05, 0.50);
  final clampedInst = installShareOverride.clamp(0.02, 0.30);
  final materialCost = rawBase * (1.0 - clampedLab - clampedInst);
  final labourCost = rawBase * clampedLab;
  final installCost = rawBase * clampedInst;

  return InteriorCostBreakdown(
    tier: tier,
    areaSqFt: effectiveArea,
    bucketAmounts: buckets,
    materialCost: materialCost,
    labourCost: labourCost,
    equipmentInstallationCost: installCost,
    wastageCost: wastage,
    taxAmount: tax,
    totalProjectCost: total,
  );
}

class InteriorConceptRecord {
  const InteriorConceptRecord({
    required this.id,
    required this.name,
    required this.category,
    required this.style,
    required this.length,
    required this.width,
    required this.height,
    required this.unit,
    required this.tier,
    required this.createdAtIso,
    this.projectId,
    this.variationIndex = 0,
    this.lightingMode = 'Warm Cove (3000K)',
    this.flooringChoice = 'Vitrified Matte Slab',
    this.wallChoice = 'Smooth Emulsion + Fluted Accent',
    this.ceilingChoice = 'Gypsum Drop + Strip Cove',
    this.furnitureNote = 'Balanced modular seating & storage',
    this.photoRef = '',
    this.customRateOverride = 0,
  });

  final String id;
  final String? projectId;
  final String name;
  final InteriorCategory category;
  final InteriorStyle style;
  final double length;
  final double width;
  final double height;
  final LengthUnit unit;
  final InteriorBudgetTier tier;
  final int variationIndex;
  final String lightingMode;
  final String flooringChoice;
  final String wallChoice;
  final String ceilingChoice;
  final String furnitureNote;
  final String photoRef;
  final double customRateOverride;
  final String createdAtIso;

  RoomDimensionResult get dimensions => computeDetailedRoomDimensions(
        RoomDimensionInput(
          length: length,
          width: width,
          height: height,
          unit: unit,
        ),
      );

  InteriorCostBreakdown get costBreakdown => computeInteriorCostBreakdown(
        category: category,
        areaSqFt: dimensions.floorAreaSqFt,
        tier: tier,
        customBaseRatePerSqFt:
            customRateOverride > 0 ? customRateOverride : null,
      );

  InteriorConceptRecord copyWith({
    String? id,
    String? projectId,
    String? name,
    InteriorCategory? category,
    InteriorStyle? style,
    double? length,
    double? width,
    double? height,
    LengthUnit? unit,
    InteriorBudgetTier? tier,
    int? variationIndex,
    String? lightingMode,
    String? flooringChoice,
    String? wallChoice,
    String? ceilingChoice,
    String? furnitureNote,
    String? photoRef,
    double? customRateOverride,
    String? createdAtIso,
  }) =>
      InteriorConceptRecord(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        name: name ?? this.name,
        category: category ?? this.category,
        style: style ?? this.style,
        length: length ?? this.length,
        width: width ?? this.width,
        height: height ?? this.height,
        unit: unit ?? this.unit,
        tier: tier ?? this.tier,
        variationIndex: variationIndex ?? this.variationIndex,
        lightingMode: lightingMode ?? this.lightingMode,
        flooringChoice: flooringChoice ?? this.flooringChoice,
        wallChoice: wallChoice ?? this.wallChoice,
        ceilingChoice: ceilingChoice ?? this.ceilingChoice,
        furnitureNote: furnitureNote ?? this.furnitureNote,
        photoRef: photoRef ?? this.photoRef,
        customRateOverride: customRateOverride ?? this.customRateOverride,
        createdAtIso: createdAtIso ?? this.createdAtIso,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'name': name,
        'category': category.name,
        'style': style.name,
        'length': length,
        'width': width,
        'height': height,
        'unit': unit.name,
        'tier': tier.name,
        'variationIndex': variationIndex,
        'lightingMode': lightingMode,
        'flooringChoice': flooringChoice,
        'wallChoice': wallChoice,
        'ceilingChoice': ceilingChoice,
        'furnitureNote': furnitureNote,
        'photoRef': photoRef,
        'customRateOverride': customRateOverride,
        'createdAtIso': createdAtIso,
      };

  factory InteriorConceptRecord.fromJson(Map<String, dynamic> json) =>
      InteriorConceptRecord(
        id: (json['id'] as String?) ?? 'IC-1',
        projectId: json['projectId'] as String?,
        name: (json['name'] as String?) ?? 'Room Concept',
        category: InteriorCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => InteriorCategory.livingRoom,
        ),
        style: InteriorStyle.values.firstWhere(
          (s) => s.name == json['style'],
          orElse: () => InteriorStyle.modernIndian,
        ),
        length: ((json['length'] as num?) ?? 16).toDouble(),
        width: ((json['width'] as num?) ?? 12).toDouble(),
        height: ((json['height'] as num?) ?? 10).toDouble(),
        unit: LengthUnit.values.firstWhere(
          (u) => u.name == json['unit'],
          orElse: () => LengthUnit.ft,
        ),
        tier: InteriorBudgetTier.values.firstWhere(
          (t) => t.name == json['tier'],
          orElse: () => InteriorBudgetTier.standard,
        ),
        variationIndex: ((json['variationIndex'] as num?) ?? 0).toInt(),
        lightingMode: (json['lightingMode'] as String?) ?? 'Warm Cove (3000K)',
        flooringChoice:
            (json['flooringChoice'] as String?) ?? 'Vitrified Matte Slab',
        wallChoice:
            (json['wallChoice'] as String?) ?? 'Smooth Emulsion + Fluted Accent',
        ceilingChoice:
            (json['ceilingChoice'] as String?) ?? 'Gypsum Drop + Strip Cove',
        furnitureNote: (json['furnitureNote'] as String?) ?? '',
        photoRef: (json['photoRef'] as String?) ?? '',
        customRateOverride:
            ((json['customRateOverride'] as num?) ?? 0).toDouble(),
        createdAtIso: (json['createdAtIso'] as String?) ??
            DateTime.now().toIso8601String().split('T').first,
      );
}
