import '../../l10n/app_localizations.dart';
import '../../worlds/world.dart';

String collectionName(AppLocalizations l, Collection c) => switch (c) {
      Collection.calm => l.collection_calm,
      Collection.cosmos => l.collection_cosmos,
      Collection.retro => l.collection_retro,
      Collection.ocean => l.collection_ocean,
      Collection.forest => l.collection_forest,
      Collection.neon => l.collection_neon,
      Collection.sunset => l.collection_sunset,
      Collection.crystal => l.collection_crystal,
      Collection.mech => l.collection_mech,
      Collection.candy => l.collection_candy,
      Collection.mono => l.collection_mono,
    };
