import 'package:zerotwoone_trade/core/constants/app_config.dart';
import 'package:zerotwoone_trade/core/json/json_reader.dart';
import 'package:zerotwoone_trade/shared/market/models/instrument.dart';
import 'package:equatable/equatable.dart';

/// The immutable universe of instruments, in display order.
class InstrumentCatalog extends Equatable {
  InstrumentCatalog(List<Instrument> instruments)
    : all = List.unmodifiable(instruments),
      _bySymbol = {for (final i in instruments) i.symbol: i};

  factory InstrumentCatalog.fromJson(JsonReader json) {
    final version = json.integer('schemaVersion');
    if (version != AppConfig.catalogSchemaVersion) {
      throw JsonFormatException(
        '${json.path}.schemaVersion',
        'unsupported version $version',
      );
    }
    final instruments = json.list('instruments', Instrument.fromJson);
    final seen = <String>{};
    for (final instrument in instruments) {
      if (!seen.add(instrument.symbol)) {
        throw JsonFormatException(
          '${json.path}.instruments',
          'duplicate symbol ${instrument.symbol}',
        );
      }
    }
    return InstrumentCatalog(instruments);
  }

  final List<Instrument> all;
  final Map<String, Instrument> _bySymbol;

  late final List<Instrument> equities = List.unmodifiable(
    all.where((i) => i.isTradable),
  );

  late final List<Instrument> indices = List.unmodifiable(
    all.where((i) => i.isIndex),
  );

  Instrument? operator [](String symbol) => _bySymbol[symbol];

  bool contains(String symbol) => _bySymbol.containsKey(symbol);

  List<Instrument> searchEquities(String query) =>
      equities.where((i) => i.matches(query)).toList(growable: false);

  @override
  List<Object> get props => [all];
}
