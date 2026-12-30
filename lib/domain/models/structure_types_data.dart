enum StructureGroup {
  residential('A. Residential Structures'),
  commercial('B. Commercial Structures'),
  industrial('C. Industrial Structures'),
  institutional('D. Institutional Structures'),
  infrastructure('E. Infrastructure'),
  structuralSystems('F. Structural Systems'),
  foundationTypes('G. Foundation Types'),
  roofSystems('H. Roof Systems');

  const StructureGroup(this.label);
  final String label;
}

class StructureTypeInfo {
  const StructureTypeInfo({
    required this.name,
    required this.group,
    required this.definition,
    required this.characteristics,
    required this.applications,
    required this.materials,
    required this.stages,
    required this.estimationReqs,
    required this.drawings,
    required this.advantages,
    required this.limitations,
  });

  final String name;
  final StructureGroup group;
  final String definition;
  final String characteristics;
  final String applications;
  final String materials;
  final String stages;
  final String estimationReqs;
  final String drawings;
  final String advantages;
  final String limitations;
}

const String structureDisclaimer =
    'Reference classification only. This module does NOT replace structural engineering design, geotechnical soil investigation, or IS/code-certified drawings.';

StructureTypeInfo _s(
  StructureGroup g,
  String name,
  String def, {
  String chars = 'Engineered per local bylaws, load path, and occupancy class.',
  String apps = 'New builds, upgrades, and feasibility planning.',
  String mats = 'Cement, aggregates, TMT steel, masonry, MEP fittings, finishes.',
  String stages = 'Survey → Soil test → Foundation → Superstructure → MEP → Finishing.',
  String est = 'Built-up/carpet area, BOQ breakdown, contingencies, tax, and labour.',
  String dwg = 'Architectural plans, structural framing, MEP layouts, elevation.',
  String adv = 'Predictable execution when supported by complete BOQ & drawings.',
  String lim = 'Final sizing & safety factors require licensed structural engineer sign-off.',
}) =>
    StructureTypeInfo(
      name: name,
      group: g,
      definition: def,
      characteristics: chars,
      applications: apps,
      materials: mats,
      stages: stages,
      estimationReqs: est,
      drawings: dwg,
      advantages: adv,
      limitations: lim,
    );

final List<StructureTypeInfo> allStructureTypes = [
  // A. Residential (8)
  _s(StructureGroup.residential, 'Individual House', 'Detached single-family residence built on a private plot.', apps: 'G to G+2 urban or semi-urban homes.', est: 'Built-up area, plinth, compound wall, sump/septic, interiors.'),
  _s(StructureGroup.residential, 'Bungalow', 'Low-rise spacious dwelling often with garden setbacks and pitched/flat roof.', mats: 'RCC, stone/brick, premium flooring, landscaping, exterior elevation.'),
  _s(StructureGroup.residential, 'Row House', 'Series of attached residences sharing party walls.', adv: 'Lower per-unit wall & thermal cost.', lim: 'Shared walls limit side fenestration.'),
  _s(StructureGroup.residential, 'Duplex', 'Two-level residential unit connected internally by a staircase.', est: 'Double-height void allowances, staircase finishes, dual bath MEP.'),
  _s(StructureGroup.residential, 'Apartment', 'Multi-family residential building with shared circulation and lifts.', est: 'Common area loading, lift/DG, fire safety, parking basement.'),
  _s(StructureGroup.residential, 'Residential Tower', 'High-rise multi-storey housing requiring shear walls or wind/seismic lateral systems.', mats: 'M30–M45 concrete, Fe 500D/550 TMT, lifts, fire fighting, façade.'),
  _s(StructureGroup.residential, 'Villa', 'Premium luxury residence with landscape, terrace, and custom interiors.'),
  _s(StructureGroup.residential, 'Farmhouse', 'Rural retreat combining residential comfort, veranda, and site development.', est: 'Borewell, boundary fencing, approach paving, solar/off-grid MEP.'),

  // B. Commercial (7)
  _s(StructureGroup.commercial, 'Office Building', 'Workspace structure with open floor plates, HVAC, and data cabling.', est: 'MEP share is typically 30–40% of total cost; glazing & lifts.'),
  _s(StructureGroup.commercial, 'Shopping Mall', 'Large retail complex with wide-span atrium, escalators, and central HVAC.', lim: 'Heavy fire, parking, and mechanical services cost.'),
  _s(StructureGroup.commercial, 'Showroom', 'Display-focused commercial bay with large storefront glazing and lighting.'),
  _s(StructureGroup.commercial, 'Hotel', 'Hospitality facility integrating guest rooms, kitchens, laundry, and life safety.'),
  _s(StructureGroup.commercial, 'Restaurant', 'Food-service facility requiring commercial exhaust, grease traps, and gas lines.'),
  _s(StructureGroup.commercial, 'Cinema', 'Acoustic long-span auditorium with tiered seating and heavy HVAC.'),
  _s(StructureGroup.commercial, 'Commercial Complex', 'Multi-tenant retail + office development with common utilities.'),

  // C. Industrial (6)
  _s(StructureGroup.industrial, 'Factory', 'Production building with crane loads, heavy floors, and high ventilation.', mats: 'PEB/structural steel, M25–M35 fibre floors, profile sheets.'),
  _s(StructureGroup.industrial, 'Warehouse', 'Clear-span storage facility with dock levelers and high-bay floors.'),
  _s(StructureGroup.industrial, 'Manufacturing Plant', 'Process-specific facility with equipment foundations and utility racks.'),
  _s(StructureGroup.industrial, 'Workshop', 'Medium-duty bay for fabrication, repair, or assembly work.'),
  _s(StructureGroup.industrial, 'Industrial Shed', 'Pre-engineered or truss-framed roof shed with minimal interior columns.', adv: 'Fast erection and lower weight per sq ft.'),
  _s(StructureGroup.industrial, 'Storage Facility', 'Dry or cold-chain storage incorporating insulated sandwich panels.'),

  // D. Institutional (7)
  _s(StructureGroup.institutional, 'School', 'Educational facility requiring wide corridors, daylight, and fire exits.'),
  _s(StructureGroup.institutional, 'College', 'Higher-education block with labs, lecture halls, and seminar rooms.'),
  _s(StructureGroup.institutional, 'Hospital', 'Healthcare building with sterile HVAC, medical gas, backups, and heavy floor loads.'),
  _s(StructureGroup.institutional, 'Laboratory', 'Technical facility needing fume exhaust, chemical-resistant surfaces, and utilities.'),
  _s(StructureGroup.institutional, 'Library', 'Reading/archive structure designed for high book-stack live loads.'),
  _s(StructureGroup.institutional, 'Auditorium', 'Long-span assembly hall with acoustic lining and stage rigging.'),
  _s(StructureGroup.institutional, 'Government Building', 'Civic building designed per CPWD/PWD schedule of rates and accessibility codes.'),

  // E. Infrastructure (10)
  _s(StructureGroup.infrastructure, 'Roads', 'Flexible (bituminous) or rigid (PQC) pavement layers over compacted subgrade.', dwg: 'Cross-section, L-section, drainage plan, camber details.'),
  _s(StructureGroup.infrastructure, 'Bridges', 'Spanning structure carrying traffic over water or valleys with piers and girders.'),
  _s(StructureGroup.infrastructure, 'Flyovers', 'Elevated urban road deck relieving grade-level traffic junctions.'),
  _s(StructureGroup.infrastructure, 'Tunnels', 'Subterranean passage lined with shotcrete, segments, or RCC.'),
  _s(StructureGroup.infrastructure, 'Culverts', 'Box or pipe cross-drainage structure under roads or embankments.'),
  _s(StructureGroup.infrastructure, 'Dams', 'Hydraulic barrier built in gravity concrete, earthfill, or rockfill.'),
  _s(StructureGroup.infrastructure, 'Water Tanks', 'Overhead (OHT) or underground (UGT) liquid-retaining RCC structures.'),
  _s(StructureGroup.infrastructure, 'Drainage Systems', 'Stormwater channels, manholes, and gravity sewer networks.'),
  _s(StructureGroup.infrastructure, 'Water Treatment Plants', 'Potable water filtration, dosing, sedimentation, and pump house.'),
  _s(StructureGroup.infrastructure, 'Sewage Treatment Plants', 'Biological/chemical wastewater treatment tanks and sludge handling.'),

  // F. Structural Systems (8)
  _s(StructureGroup.structuralSystems, 'Load-Bearing Structures', 'Walls directly transfer gravity loads down to strip footings.', adv: 'Economical up to G+1 with good soil.', lim: 'Poor seismic ductility & hard to remodel walls.'),
  _s(StructureGroup.structuralSystems, 'RCC Framed Structures', 'Column-beam-slab skeleton carrying loads independently of infill walls.', adv: 'Flexible room layouts & strong seismic performance.'),
  _s(StructureGroup.structuralSystems, 'Steel Framed Structures', 'Hot-rolled or PEB steel columns and girders bolted/welded together.', adv: 'Fast erection, recyclability, long spans.', lim: 'Needs fire & corrosion protection.'),
  _s(StructureGroup.structuralSystems, 'Composite Structures', 'Steel beams/columns paired with concrete slabs via shear connectors.'),
  _s(StructureGroup.structuralSystems, 'Precast Structures', 'Factory-cast beams, slabs, and wall panels assembled by crane on site.'),
  _s(StructureGroup.structuralSystems, 'Prestressed Concrete Structures', 'Tendons tensioned pre/post-pour to carry long spans with low deflection.'),
  _s(StructureGroup.structuralSystems, 'Truss Structures', 'Triangulated members carrying roof loads primarily in axial tension/compression.'),
  _s(StructureGroup.structuralSystems, 'Shear Wall Structures', 'Reinforced concrete vertical walls resisting lateral wind and earthquake forces.'),

  // G. Foundation Types (7)
  _s(StructureGroup.foundationTypes, 'Isolated Footing', 'Individual pad/sloped footing supporting a single column.', apps: 'Low-to-mid-rise buildings on firm soil.'),
  _s(StructureGroup.foundationTypes, 'Combined Footing', 'Single footing supporting two or more closely spaced columns.'),
  _s(StructureGroup.foundationTypes, 'Strip Footing', 'Continuous footing beneath load-bearing masonry or concrete walls.'),
  _s(StructureGroup.foundationTypes, 'Raft Foundation', 'Thick reinforced mat spanning the entire building footprint for weak soil or basements.'),
  _s(StructureGroup.foundationTypes, 'Pile Foundation', 'Deep driven or bored concrete piles transferring loads to deep strata/rock.'),
  _s(StructureGroup.foundationTypes, 'Well Foundation', 'Heavy caisson foundation commonly used for bridge piers in riverbeds.'),
  _s(StructureGroup.foundationTypes, 'Under-Reamed Pile Foundation', 'Bored piles with bulbs designed for expansive black cotton soils.'),

  // H. Roof Systems (6)
  _s(StructureGroup.roofSystems, 'RCC Flat Slab', 'Beamless slab resting directly on columns with drops/capitals.', adv: 'Higher clear ceiling height and quick shuttering.'),
  _s(StructureGroup.roofSystems, 'Conventional RCC Slab', 'Slab supported on concrete beams and columns (one-way or two-way).'),
  _s(StructureGroup.roofSystems, 'Steel Truss Roof', 'Purlins & profiled metal sheets carried over pitched steel trusses.'),
  _s(StructureGroup.roofSystems, 'Pitched Roof', 'Sloped roof using tiles, sheets, or RCC for rapid rainwater shedding.'),
  _s(StructureGroup.roofSystems, 'Shell Roof', 'Thin curved concrete membrane carrying loads mainly by membrane action.'),
  _s(StructureGroup.roofSystems, 'Precast Roof', 'Hollow-core or T-beam precast planks hoisted onto supports.'),
];
