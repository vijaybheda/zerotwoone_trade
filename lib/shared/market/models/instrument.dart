import 'package:equatable/equatable.dart';
import 'package:zerotwoone_trade/core/json/json_reader.dart';
import 'package:zerotwoone_trade/core/money/money.dart';

enum Exchange { nse, bse, unknown }

enum Segment { equity, indices, unknown }

/// Static reference data for a listed instrument. Live values are in `Quote`.
class Instrument extends Equatable {
  const Instrument({
    required this.token,
    required this.symbol,
    required this.name,
    required this.exchange,
    required this.segment,
    required this.sector,
    required this.tickSize,
    required this.lotSize,
    required this.prevClose,
    this.isin,
    this.industry,
    this.logoUrl,
    this.faceValue,
    this.week52High,
    this.week52Low,
    this.marketCapCrore,
  });

  factory Instrument.fromJson(JsonReader json) {
    final tickSize = json.decimal('tickSize');
    if (!tickSize.isPositive) {
      throw JsonFormatException('${json.path}.tickSize', 'must be positive');
    }
    final lotSize = json.integer('lotSize');
    if (lotSize < 1) {
      throw JsonFormatException('${json.path}.lotSize', 'must be at least 1');
    }
    return Instrument(
      token: json.integer('token'),
      symbol: json.string('symbol'),
      name: json.string('name'),
      exchange: json.enumValue(
        'exchange',
        Exchange.values,
        fallback: Exchange.unknown,
      ),
      segment: json.enumValue(
        'segment',
        Segment.values,
        fallback: Segment.unknown,
      ),
      sector: json.string('sector'),
      industry: json.optionalString('industry'),
      isin: json.optionalString('isin'),
      logoUrl: json.httpsUrl('logoUrl'),
      tickSize: tickSize,
      lotSize: lotSize,
      prevClose: json.decimal('prevClose'),
      faceValue: json.has('faceValue') ? json.decimal('faceValue') : null,
      week52High: json.has('week52High') ? json.decimal('week52High') : null,
      week52Low: json.has('week52Low') ? json.decimal('week52Low') : null,
      marketCapCrore: json.optionalInteger('marketCapCr'),
    );
  }

  final int token;
  final String symbol;
  final String name;
  final Exchange exchange;
  final Segment segment;
  final String sector;
  final String? industry;
  final String? isin;
  final Uri? logoUrl;
  final Money tickSize;
  final int lotSize;
  final Money prevClose;
  final Money? faceValue;
  final Money? week52High;
  final Money? week52Low;
  final int? marketCapCrore;

  bool get isTradable => segment == Segment.equity;

  bool get isIndex => segment == Segment.indices;

  /// One or two letters used when the logo is missing or still loading.
  String get monogram {
    final words = name
        .split(RegExp(r'\s+'))
        .where(
          (w) =>
              w.isNotEmpty &&
              w[0].toUpperCase() != w[0].toLowerCase() &&
              !_monogramStopWords.contains(w.toLowerCase()),
        )
        .toList();
    if (words.length >= 2) return '${words[0][0]}${words[1][0]}'.toUpperCase();
    return symbol.substring(0, symbol.length < 2 ? symbol.length : 2);
  }

  static const Set<String> _monogramStopWords = {
    'ltd',
    'ltd.',
    'limited',
    'of',
    'and',
    'the',
  };

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return symbol.toLowerCase().contains(q) ||
        name.toLowerCase().contains(q) ||
        sector.toLowerCase().contains(q) ||
        (industry?.toLowerCase().contains(q) ?? false) ||
        (isin?.toLowerCase() == q);
  }

  @override
  List<Object?> get props => [token, symbol];
}
