class StateDmv {
  const StateDmv({
    required this.code,
    required this.name,
    required this.agency,
    required this.url,
    this.aliases = const [],
  });

  final String code;
  final String name;
  final String agency;
  final String url;
  final List<String> aliases;
}

class StateDmvs {
  const StateDmvs._();

  static const usaGovDirectory =
      "https://www.usa.gov/state-motor-vehicle-services";

  static const all = <StateDmv>[
    StateDmv(
      code: "AL",
      name: "Alabama",
      agency: "ALEA Driver License",
      url: "https://www.alea.gov/dps/driver-license",
    ),
    StateDmv(
      code: "AK",
      name: "Alaska",
      agency: "Alaska DMV",
      url: "https://dmv.alaska.gov",
    ),
    StateDmv(
      code: "AZ",
      name: "Arizona",
      agency: "ADOT MVD",
      url: "https://azdot.gov/mvd",
      aliases: ["arizona"],
    ),
    StateDmv(
      code: "AR",
      name: "Arkansas",
      agency: "Arkansas DFA Motor Vehicle",
      url: "https://www.dfa.arkansas.gov/office/motor-vehicle",
    ),
    StateDmv(
      code: "CA",
      name: "California",
      agency: "California DMV",
      url: "https://www.dmv.ca.gov",
      aliases: ["califórnia", "california"],
    ),
    StateDmv(
      code: "CO",
      name: "Colorado",
      agency: "Colorado DMV",
      url: "https://dmv.colorado.gov",
    ),
    StateDmv(
      code: "CT",
      name: "Connecticut",
      agency: "Connecticut DMV",
      url: "https://portal.ct.gov/dmv",
    ),
    StateDmv(
      code: "DE",
      name: "Delaware",
      agency: "Delaware DMV",
      url: "https://dmv.de.gov",
    ),
    StateDmv(
      code: "DC",
      name: "District of Columbia",
      agency: "DC DMV",
      url: "https://dmv.dc.gov",
      aliases: ["washington dc", "washington, dc", "district of columbia"],
    ),
    StateDmv(
      code: "FL",
      name: "Florida",
      agency: "FLHSMV",
      url: "https://www.flhsmv.gov",
      aliases: ["flórida", "florida"],
    ),
    StateDmv(
      code: "GA",
      name: "Georgia",
      agency: "Georgia DDS",
      url: "https://dds.georgia.gov",
      aliases: ["geórgia", "georgia"],
    ),
    StateDmv(
      code: "HI",
      name: "Hawaii",
      agency: "Hawaii motor vehicle",
      url: "https://hidot.hawaii.gov",
      aliases: ["havaí", "hawaii"],
    ),
    StateDmv(
      code: "ID",
      name: "Idaho",
      agency: "Idaho DMV",
      url: "https://itd.idaho.gov/dmv",
    ),
    StateDmv(
      code: "IL",
      name: "Illinois",
      agency: "Illinois Secretary of State",
      url: "https://www.ilsos.gov",
    ),
    StateDmv(
      code: "IN",
      name: "Indiana",
      agency: "Indiana BMV",
      url: "https://www.in.gov/bmv",
    ),
    StateDmv(
      code: "IA",
      name: "Iowa",
      agency: "Iowa DOT",
      url: "https://iowadot.gov/dmv-services",
    ),
    StateDmv(
      code: "KS",
      name: "Kansas",
      agency: "Kansas Division of Vehicles",
      url: "https://www.ksrevenue.gov/dovindex.html",
    ),
    StateDmv(
      code: "KY",
      name: "Kentucky",
      agency: "Kentucky Drive",
      url: "https://drive.ky.gov",
    ),
    StateDmv(
      code: "LA",
      name: "Louisiana",
      agency: "Louisiana OMV",
      url: "https://expresslane.la.gov",
      aliases: ["louisiana", "luisiana"],
    ),
    StateDmv(
      code: "ME",
      name: "Maine",
      agency: "Maine BMV",
      url: "https://www.maine.gov/sos/bmv",
    ),
    StateDmv(
      code: "MD",
      name: "Maryland",
      agency: "Maryland MVA",
      url: "https://mva.maryland.gov",
    ),
    StateDmv(
      code: "MA",
      name: "Massachusetts",
      agency: "Massachusetts RMV",
      url: "https://www.mass.gov/rmv",
    ),
    StateDmv(
      code: "MI",
      name: "Michigan",
      agency: "Michigan SOS",
      url: "https://www.michigan.gov/sos",
    ),
    StateDmv(
      code: "MN",
      name: "Minnesota",
      agency: "Minnesota DVS",
      url: "https://dps.mn.gov/divisions/dvs",
    ),
    StateDmv(
      code: "MS",
      name: "Mississippi",
      agency: "Mississippi DPS",
      url: "https://www.dps.ms.gov",
    ),
    StateDmv(
      code: "MO",
      name: "Missouri",
      agency: "Missouri DOR",
      url: "https://dor.mo.gov/driver-license",
    ),
    StateDmv(
      code: "MT",
      name: "Montana",
      agency: "Montana MVD",
      url: "https://mvdmt.gov",
    ),
    StateDmv(
      code: "NE",
      name: "Nebraska",
      agency: "Nebraska DMV",
      url: "https://dmv.nebraska.gov",
    ),
    StateDmv(
      code: "NV",
      name: "Nevada",
      agency: "Nevada DMV",
      url: "https://dmv.nv.gov",
    ),
    StateDmv(
      code: "NH",
      name: "New Hampshire",
      agency: "New Hampshire DMV",
      url: "https://www.dmv.nh.gov",
    ),
    StateDmv(
      code: "NJ",
      name: "New Jersey",
      agency: "New Jersey MVC",
      url: "https://www.nj.gov/mvc",
      aliases: ["nova jersey", "nueva jersey", "new jersey"],
    ),
    StateDmv(
      code: "NM",
      name: "New Mexico",
      agency: "New Mexico MVD",
      url: "https://www.mvd.newmexico.gov",
      aliases: ["novo méxico", "nuevo méxico", "nuevo mexico", "new mexico"],
    ),
    StateDmv(
      code: "NY",
      name: "New York",
      agency: "New York DMV",
      url: "https://dmv.ny.gov",
      aliases: ["nova york", "nueva york", "new york"],
    ),
    StateDmv(
      code: "NC",
      name: "North Carolina",
      agency: "NCDMV",
      url: "https://www.ncdot.gov/dmv",
      aliases: ["carolina do norte", "carolina del norte", "north carolina"],
    ),
    StateDmv(
      code: "ND",
      name: "North Dakota",
      agency: "North Dakota DOT",
      url: "https://www.dot.nd.gov/driver",
      aliases: ["dakota do norte", "dakota del norte", "north dakota"],
    ),
    StateDmv(
      code: "OH",
      name: "Ohio",
      agency: "Ohio BMV",
      url: "https://www.bmv.ohio.gov",
    ),
    StateDmv(
      code: "OK",
      name: "Oklahoma",
      agency: "Oklahoma DPS",
      url: "https://oklahoma.gov/dps.html",
    ),
    StateDmv(
      code: "OR",
      name: "Oregon",
      agency: "Oregon DMV",
      url: "https://www.oregon.gov/odot/dmv",
    ),
    StateDmv(
      code: "PA",
      name: "Pennsylvania",
      agency: "PennDOT DMV",
      url: "https://www.pa.gov/agencies/dmv",
      aliases: ["pensilvânia", "pensilvania", "pennsylvania"],
    ),
    StateDmv(
      code: "RI",
      name: "Rhode Island",
      agency: "Rhode Island DMV",
      url: "https://dmv.ri.gov",
    ),
    StateDmv(
      code: "SC",
      name: "South Carolina",
      agency: "South Carolina DMV",
      url: "https://dmv.sc.gov",
      aliases: ["carolina do sul", "carolina del sur", "south carolina"],
    ),
    StateDmv(
      code: "SD",
      name: "South Dakota",
      agency: "South Dakota motor vehicle",
      url: "https://dor.sd.gov/individuals/motor-vehicle",
      aliases: ["dakota do sul", "dakota del sur", "south dakota"],
    ),
    StateDmv(
      code: "TN",
      name: "Tennessee",
      agency: "Tennessee Driver Services",
      url: "https://www.tn.gov/safety/driver-services.html",
    ),
    StateDmv(
      code: "TX",
      name: "Texas",
      agency: "Texas DPS Driver License",
      url: "https://www.dps.texas.gov/section/driver-license",
    ),
    StateDmv(
      code: "UT",
      name: "Utah",
      agency: "Utah DMV",
      url: "https://dmv.utah.gov",
    ),
    StateDmv(
      code: "VT",
      name: "Vermont",
      agency: "Vermont DMV",
      url: "https://dmv.vermont.gov",
    ),
    StateDmv(
      code: "VA",
      name: "Virginia",
      agency: "Virginia DMV",
      url: "https://www.dmv.virginia.gov",
      aliases: ["virgínia", "virginia"],
    ),
    StateDmv(
      code: "WA",
      name: "Washington",
      agency: "Washington DOL",
      url: "https://dol.wa.gov",
      aliases: ["washington state", "estado de washington"],
    ),
    StateDmv(
      code: "WV",
      name: "West Virginia",
      agency: "West Virginia DMV",
      url: "https://dmv.wv.gov",
      aliases: ["virgínia ocidental", "virginia occidental", "west virginia"],
    ),
    StateDmv(
      code: "WI",
      name: "Wisconsin",
      agency: "Wisconsin DMV",
      url: "https://wisconsindot.gov/Pages/online-srvcs/external/dmv.aspx",
    ),
    StateDmv(
      code: "WY",
      name: "Wyoming",
      agency: "Wyoming Driver Services",
      url: "https://www.dot.state.wy.us/driverservices",
    ),
  ];

  static StateDmv? byCode(String? code) {
    if (code == null || code.isEmpty) return null;
    final upper = code.toUpperCase();
    for (final state in all) {
      if (state.code == upper) return state;
    }
    return null;
  }

  static StateDmv? detect(String input) {
    final text = " ${input.toLowerCase()} ";
    StateDmv? match;
    var longest = 0;
    for (final state in all) {
      final names = <String>{state.name.toLowerCase(), ...state.aliases};
      for (final name in names) {
        if (name.length < 4) continue;
        final found = text.contains(name);
        if (found && name.length > longest) {
          match = state;
          longest = name.length;
        }
      }
    }
    return match;
  }
}
