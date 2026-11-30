import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

const _sellerId = 1159210;
const _api = 'https://api.digiseller.com/api';
const _currencies = 'rubDefault';
const _categories = {'Mobile Game', 'Service'};

class _Meta {
  final String name;
  final String category;

  const _Meta(this.name, this.category);
}

const _meta = <String, _Meta>{
  '4172384': _Meta('Steam RU and CIS', 'Service'),
  '5226638': _Meta('Steam KZ and CIS', 'Service'),
  '5275956': _Meta('Telegram Stars', 'Service'),
  '4417543': _Meta('PUBG mobile', 'Mobile Game'),
  '5959080': _Meta('Genshin Impact', 'Mobile Game'),
  '6404737': _Meta('Honkai Star Rail', 'Mobile Game'),
  '6405121': _Meta('Zenless Zone Zero', 'Mobile Game'),
  '5139575': _Meta('Wuthering Waves', 'Mobile Game'),
  '4952542': _Meta('Mobile Legends RU', 'Mobile Game'),
  '4650128': _Meta('Mobile Legends Global', 'Mobile Game'),
  '4984546': _Meta('Watcher Of Realms', 'Mobile Game'),
  '4788059': _Meta('Marvel Rivals', 'Mobile Game'),
  '4681339': _Meta('Blood Strike', 'Mobile Game'),
  '4795995': _Meta('Delta Force', 'Mobile Game'),
  '5663640': _Meta('Where Winds Meet', 'Mobile Game'),
  '5381526': _Meta('Free Fire RU and CIS', 'Mobile Game'),
  '4796092': _Meta('Once Human', 'Mobile Game'),
  '5062486': _Meta('Identity V', 'Mobile Game'),
  '4705898': _Meta('Arena Breakout Infinite', 'Mobile Game'),
  '4832098': _Meta('Punishing Gray Raven', 'Mobile Game'),
  '4653503': _Meta('Arena Breakout Mobile', 'Mobile Game'),
  '5061592': _Meta('Super Sus', 'Mobile Game'),
  '5303678': _Meta('State Of Survival', 'Mobile Game'),
  '5250357': _Meta('Life Makeover', 'Mobile Game'),
  '5063110': _Meta('Love And Deepspace', 'Mobile Game'),
  '5303684': _Meta('Azur Lane', 'Mobile Game'),
  '5431874': _Meta('Mech Arena', 'Mobile Game'),
  '4832312': _Meta('Honor Of Kings', 'Mobile Game'),
  '5102636': _Meta('Afk Journey', 'Mobile Game'),
  '5250623': _Meta('Path To Nowhere', 'Mobile Game'),
  '5399785': _Meta('Destiny Rising', 'Mobile Game'),
  '5059168': _Meta('Free Fire Global', 'Mobile Game'),
};

const _textLabelOverrides = <String, String>{'4172384': 'Steam login', '5226638': 'Steam login'};

const _unitLabelOverrides = <String, String>{'4172384': 'Steam RUB', '5226638': 'Steam KZT', '5275956': 'Stars'};

class _Field {
  final int order;
  final String name;
  final bool isPriceImage;
  final String handler;
  final Map<String, num>? priceImages;
  final List<String> expectedData;

  const _Field({
    required this.order,
    required this.name,
    required this.isPriceImage,
    required this.handler,
    required this.priceImages,
    required this.expectedData,
  });
}

class _Product {
  final String digisellerId;
  final String name;
  final String description;
  final String category;
  final List<_Field> fields;

  const _Product({
    required this.digisellerId,
    required this.name,
    required this.description,
    required this.category,
    required this.fields,
  });

  String get imageUrl => name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '_');
}

Future<void> main(List<String> args) async {
  var outDir = 'tool/output';
  for (final arg in args) {
    if (arg.startsWith('--out-dir=')) outDir = arg.substring('--out-dir='.length);
  }

  final client = http.Client();
  final products = <_Product>[];
  try {
    final catalog = await _getJsonp(
      client,
      Uri.parse('$_api/shop/products?seller_id=$_sellerId&category_id=0&rows=100&format=json'),
    );
    final ids = (catalog['product'] as List).map((p) => (p as Map)['id'].toString()).toList();
    stdout.writeln('Catalog: ${ids.length} products');

    for (final id in ids) {
      final ru = await _fetchProduct(client, id, 'ru-RU');
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final en = await _fetchProduct(client, id, 'en-US');
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final product = _buildProduct(id, ru, en);
      products.add(product);
      stdout.writeln('OK $id ${product.name} (${product.fields.length} fields)');
    }
  } finally {
    client.close();
  }

  _validate(products);

  final dir = Directory(outDir)..createSync(recursive: true);
  final uuid = const Uuid();
  final productIds = {for (final p in products) p.digisellerId: uuid.v4()};

  File('${dir.path}/seed_digiseller_products.sql').writeAsStringSync(_buildSql(products, productIds, uuid));
  File('${dir.path}/products.tsv').writeAsStringSync(_buildProductsTsv(products, productIds));
  File('${dir.path}/product_fields.tsv').writeAsStringSync(_buildFieldsTsv(products, productIds));

  final fieldCount = products.fold<int>(0, (sum, p) => sum + p.fields.length);
  stdout.writeln('Done: ${products.length} products, $fieldCount fields -> ${dir.path}');
}

Future<Map<String, dynamic>> _getJsonp(http.Client client, Uri url) async {
  Object? lastError;
  for (var attempt = 1; attempt <= 3; attempt++) {
    try {
      final res = await client.get(url);
      if (res.statusCode == 200) {
        final body = utf8.decode(res.bodyBytes);
        final start = body.indexOf('{');
        final end = body.lastIndexOf('}');
        if (start != -1 && end > start) {
          final data = jsonDecode(body.substring(start, end + 1)) as Map<String, dynamic>;
          if (data['retval'].toString() == '0') return data;
          lastError = 'retval=${data['retval']} ${data['retdesc']}';
        }
      } else {
        lastError = 'HTTP ${res.statusCode}';
      }
    } catch (e) {
      lastError = e;
    }
    await Future<void>.delayed(Duration(milliseconds: 500 * attempt));
  }
  throw StateError('Request failed for $url: $lastError');
}

Future<Map<String, dynamic>> _fetchProduct(http.Client client, String id, String lang) async {
  final data = await _getJsonp(client, Uri.parse('$_api/products/$id/data?currency=RUR&lang=$lang&format=json'));
  return data['product'] as Map<String, dynamic>;
}

_Product _buildProduct(String id, Map<String, dynamic> ru, Map<String, dynamic> en) {
  final meta = _meta[id];
  if (meta == null) stderr.writeln('WARNING: no metadata for $id, using fallback name and category');
  final name = meta?.name ?? (en['name'] as String).split('|').first.trim();
  final category = meta?.category ?? 'Mobile Game';

  return _Product(
    digisellerId: id,
    name: name,
    description: _cleanDescription(ru['info'] as String? ?? '', ru['add_info'] as String? ?? ''),
    category: category,
    fields: _buildFields(id, ru, en),
  );
}

List<_Field> _buildFields(String id, Map<String, dynamic> ru, Map<String, dynamic> en) {
  final fields = <_Field>[];
  var order = 0;
  final base = ((ru['prices'] as Map?)?['initial'] as Map?)?['RUB'] as num?;

  for (final option in (en['options'] as List? ?? const [])) {
    final o = option as Map<String, dynamic>;
    final type = o['type'] as String;
    final label = (o['label'] as String).trim();
    final variants = ((o['variants'] as List?) ?? const [])
        .cast<Map<String, dynamic>>()
        .where((v) => (v['visible'] ?? 1) != 0)
        .toList();

    switch (type) {
      case 'checkbox':
        continue;
      case 'text':
        final fieldName = _textLabelOverrides[id] ?? label;
        fields.add(
          _Field(
            order: order,
            name: fieldName,
            isPriceImage: false,
            handler: 'InputField',
            priceImages: null,
            expectedData: [fieldName],
          ),
        );
      case 'select':
        fields.add(
          _Field(
            order: order,
            name: label,
            isPriceImage: false,
            handler: 'DropdownList',
            priceImages: null,
            expectedData: variants.map((v) => (v['text'] as String).trim()).toList(),
          ),
        );
      case 'radio':
        if (base == null) throw StateError('Product $id has a radio option but no base RUB price');
        final prices = <String, num>{};
        for (final v in variants) {
          final text = (v['text'] as String).trim();
          if (prices.containsKey(text)) throw StateError('Product $id has duplicate variant "$text"');
          prices[text] = _roundPrice(base + (v['modify_value'] as num? ?? 0));
        }
        fields.add(
          _Field(
            order: order,
            name: label,
            isPriceImage: true,
            handler: 'RadioList',
            priceImages: prices,
            expectedData: prices.keys.toList(),
          ),
        );
      default:
        throw StateError('Product $id has unsupported option type "$type"');
    }
    order += 10;
  }

  if (ru['collection'] == 'unit') {
    final unitPrice = (ru['units'] as Map?)?['price'] as num?;
    if (unitPrice == null) throw StateError('Unit product $id has no units.price');
    final unitName = _unitLabelOverrides[id] ?? ((en['prices_unit'] as Map)['unit_name'] as String).trim();
    fields.add(
      _Field(
        order: order,
        name: unitName,
        isPriceImage: true,
        handler: 'InputField',
        priceImages: {unitName: unitPrice},
        expectedData: [unitName],
      ),
    );
  }

  return fields;
}

num _roundPrice(num value) {
  final rounded = (value * 100).round() / 100;
  return rounded == rounded.truncate() ? rounded.truncate() : rounded;
}

String _cleanDescription(String info, String addInfo) {
  final main = _stripHtml(info);
  final extra = _stripHtml(addInfo);
  return extra.isEmpty ? main : '$main Дополнительная информация: $extra';
}

String _stripHtml(String html) {
  var text = html.replaceAll(RegExp(r'<br\s*/?>|</delivery>|</attention>|</p>', caseSensitive: false), ' ');
  text = text.replaceAll(RegExp(r'<[^>]+>'), '');
  text = text
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&amp;', '&');
  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}

void _validate(List<_Product> products) {
  final errors = <String>[];
  for (final p in products) {
    final tag = '${p.digisellerId} ${p.name}';
    if (p.name.isEmpty) errors.add('$tag: empty name');
    if (p.description.isEmpty) errors.add('$tag: empty description');
    if (!_categories.contains(p.category)) errors.add('$tag: bad category ${p.category}');
    if (RegExp(r'<[^>]+>').hasMatch(p.description)) errors.add('$tag: HTML left in description');
    if (p.fields.isEmpty) errors.add('$tag: no fields');
    if (p.fields.where((f) => f.isPriceImage).length != 1) errors.add('$tag: needs exactly one price field');

    for (final f in p.fields) {
      final ftag = '$tag / ${f.name}';
      if (f.name.isEmpty) errors.add('$ftag: empty fieldName');
      if (f.expectedData.isEmpty) errors.add('$ftag: empty expectedData');
      switch (f.handler) {
        case 'InputField':
          if (f.expectedData.length != 1 || f.expectedData.first != f.name) {
            errors.add('$ftag: expectedData must be [fieldName]');
          }
          if (f.isPriceImage) {
            final prices = f.priceImages;
            if (prices == null || prices.length != 1 || prices[f.name] == null || prices[f.name]! <= 0) {
              errors.add('$ftag: bad linear priceImages');
            }
          } else if (f.priceImages != null) {
            errors.add('$ftag: priceImages must be null');
          }
        case 'DropdownList':
          if (f.isPriceImage || f.priceImages != null) errors.add('$ftag: dropdown must not be a price field');
        case 'RadioList':
          final prices = f.priceImages;
          if (!f.isPriceImage || prices == null) {
            errors.add('$ftag: radio must be a price field');
          } else {
            if (prices.length != f.expectedData.length || !f.expectedData.every(prices.containsKey)) {
              errors.add('$ftag: expectedData and priceImages keys differ');
            }
            if (prices.values.any((v) => v <= 0)) errors.add('$ftag: non-positive price');
          }
        default:
          errors.add('$ftag: unknown handler ${f.handler}');
      }
    }
  }

  if (errors.isNotEmpty) {
    for (final e in errors) {
      stderr.writeln('VALIDATION: $e');
    }
    exit(1);
  }
}

String _q(String value) => "'${value.replaceAll("'", "''")}'";

String _arr(List<String> values) => 'ARRAY[${values.map(_q).join(', ')}]::text[]';

String _buildSql(List<_Product> products, Map<String, String> productIds, Uuid uuid) {
  final b = StringBuffer()
    ..writeln('-- Generated by tool/scrape_digiseller.dart (seller_id=$_sellerId)')
    ..writeln('-- Paste into Supabase Dashboard -> SQL Editor')
    ..writeln('BEGIN;')
    ..writeln();

  for (final p in products) {
    final pid = productIds[p.digisellerId]!;
    b
      ..writeln('-- Digiseller ID: ${p.digisellerId} | ${p.name}')
      ..writeln('INSERT INTO public.product (id, name, description, "imageUrl", currencies, category)')
      ..writeln(
        "VALUES (${_q(pid)}, ${_q(p.name)}, ${_q(p.description)}, ${_q(p.imageUrl)}, ${_q(_currencies)}, ${_q(p.category)});",
      )
      ..writeln()
      ..writeln(
        'INSERT INTO public."productField" (id, "productId", "order", "fieldName", "isPriceImage", handler, "priceImages", "expectedData")',
      )
      ..writeln('VALUES');
    final rows = p.fields.map((f) {
      final prices = f.priceImages == null ? 'NULL' : '${_q(jsonEncode(f.priceImages))}::jsonb';
      return '  (${_q(uuid.v4())}, ${_q(pid)}, ${f.order}, ${_q(f.name)}, ${f.isPriceImage}, ${_q(f.handler)}, $prices, ${_arr(f.expectedData)})';
    });
    b
      ..writeln('${rows.join(',\n')};')
      ..writeln();
  }

  b.writeln('COMMIT;');
  return b.toString();
}

String _tsv(String value) => value.replaceAll(RegExp(r'[\t\r\n]+'), ' ');

String _buildProductsTsv(List<_Product> products, Map<String, String> productIds) {
  final b = StringBuffer()..writeln('id\tname\tdescription\timageUrl\tcurrencies\tcategory');
  for (final p in products) {
    b.writeln(
      [
        productIds[p.digisellerId],
        p.name,
        p.description,
        p.imageUrl,
        _currencies,
        p.category,
      ].map((v) => _tsv('$v')).join('\t'),
    );
  }
  return b.toString();
}

String _buildFieldsTsv(List<_Product> products, Map<String, String> productIds) {
  final b = StringBuffer()..writeln('productId\torder\tfieldName\tisPriceImage\thandler\tpriceImages\texpectedData');
  for (final p in products) {
    for (final f in p.fields) {
      b.writeln(
        [
          productIds[p.digisellerId],
          f.order,
          f.name,
          f.isPriceImage,
          f.handler,
          f.priceImages == null ? '' : jsonEncode(f.priceImages),
          jsonEncode(f.expectedData),
        ].map((v) => _tsv('$v')).join('\t'),
      );
    }
  }
  return b.toString();
}
