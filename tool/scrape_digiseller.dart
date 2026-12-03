import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

const _sellerId = 1159210;
const _api = 'https://api.digiseller.com/api';
const _categories = {'Mobile Game', 'Service'};

class _Meta {
  final String name;
  final String category;
  final String? shortEn;
  final String? shortRu;

  const _Meta(this.name, this.category, {this.shortEn, this.shortRu});
}

const _meta = <String, _Meta>{
  '4172384': _Meta(
    'Steam RU and CIS',
    'Service',
    shortEn: 'Top-up | Autodelivery',
    shortRu: 'Пополнение | Автодоставка',
  ),
  '5226638': _Meta(
    'Steam KZ and CIS',
    'Service',
    shortEn: 'Top-up | Autodelivery',
    shortRu: 'Пополнение | Автодоставка',
  ),
  '5275956': _Meta(
    'Telegram Stars',
    'Service',
    shortEn: 'by @username | Automatic delivery',
    shortRu: 'по @username | Автодоставка',
  ),
  '4417543': _Meta('PUBG mobile', 'Mobile Game'),
  '5959080': _Meta('Genshin Impact', 'Mobile Game'),
  '6404737': _Meta('Honkai Star Rail', 'Mobile Game'),
  '6405121': _Meta('Zenless Zone Zero', 'Mobile Game'),
  '5139575': _Meta('Wuthering Waves', 'Mobile Game'),
  '4952542': _Meta(
    'Mobile Legends RU',
    'Mobile Game',
    shortEn: 'Diamonds / Pass | by UID | Auto',
    shortRu: 'Алмазы / Пропуск | по ID | Авто',
  ),
  '4650128': _Meta(
    'Mobile Legends Global',
    'Mobile Game',
    shortEn: 'Diamonds / Pass | by UID | Auto',
    shortRu: 'Алмазы / Пропуск | по ID | Авто',
  ),
  '4984546': _Meta('Watcher Of Realms', 'Mobile Game'),
  '4788059': _Meta('Marvel Rivals', 'Mobile Game'),
  '4681339': _Meta('Blood Strike', 'Mobile Game'),
  '4795995': _Meta('Delta Force', 'Mobile Game'),
  '5663640': _Meta('Where Winds Meet', 'Mobile Game'),
  '5381526': _Meta(
    'Free Fire RU and CIS',
    'Mobile Game',
    shortEn: 'Diamonds | by UID | Autodelivery',
    shortRu: 'Алмазы | по UID | Автодоставка',
  ),
  '4796092': _Meta('Once Human', 'Mobile Game'),
  '5062486': _Meta('Identity V', 'Mobile Game'),
  '4705898': _Meta('Arena Breakout Infinite', 'Mobile Game'),
  '4832098': _Meta('Punishing Gray Raven', 'Mobile Game'),
  '4653503': _Meta('Arena Breakout Mobile', 'Mobile Game'),
  '5061592': _Meta('Super Sus', 'Mobile Game'),
  '5303678': _Meta('State Of Survival', 'Mobile Game'),
  '5250357': _Meta('Life Makeover', 'Mobile Game'),
  '5063110': _Meta(
    'Love And Deepspace',
    'Mobile Game',
    shortEn: 'Crystals / AurumPass | by ID',
    shortRu: 'Кристаллы / Пропуск | по ID | Автодоставка',
  ),
  '5303684': _Meta('Azur Lane', 'Mobile Game'),
  '5431874': _Meta('Mech Arena', 'Mobile Game'),
  '4832312': _Meta('Honor Of Kings', 'Mobile Game'),
  '5102636': _Meta('Afk Journey', 'Mobile Game', shortEn: 'Crystals / Gazette | by ID'),
  '5250623': _Meta('Path To Nowhere', 'Mobile Game'),
  '5399785': _Meta('Destiny Rising', 'Mobile Game'),
  '5059168': _Meta(
    'Free Fire Global',
    'Mobile Game',
    shortEn: 'Diamonds | by UID | Autodelivery',
    shortRu: 'Алмазы | по UID | Автодоставка',
  ),
};

/// Digiseller returns the unit name in Russian even for `en-US`; override those.
const _unitLabelEnOverrides = <String, String>{'5275956': 'Stars'};

class _FieldInputItem {
  final String value;
  final String valueRu;
  final int order;

  const _FieldInputItem({required this.value, required this.valueRu, required this.order});
}

class _PriceImageRow {
  final String nominal;
  final String value;

  const _PriceImageRow({required this.nominal, required this.value});
}

class _Field {
  final int order;
  final String fieldName;
  final String fieldNameRu;
  final bool isPriceImage;
  final String handler;
  final String? descriptionRu;
  final String? descriptionEng;
  final List<_FieldInputItem> inputList;
  final List<_PriceImageRow> priceImages;

  const _Field({
    required this.order,
    required this.fieldName,
    required this.fieldNameRu,
    required this.isPriceImage,
    required this.handler,
    required this.descriptionRu,
    required this.descriptionEng,
    required this.inputList,
    required this.priceImages,
  });
}

class _Product {
  final String digisellerId;
  final String name;
  final String descriptionRu;
  final String descriptionEng;
  final String shortDescriptionRu;
  final String shortDescriptionEng;
  final String category;
  final String adPrice;
  final List<_Field> fields;

  const _Product({
    required this.digisellerId,
    required this.name,
    required this.descriptionRu,
    required this.descriptionEng,
    required this.shortDescriptionRu,
    required this.shortDescriptionEng,
    required this.category,
    required this.adPrice,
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
  File('${dir.path}/field_input_list.tsv').writeAsStringSync(_buildInputListTsv(products));
  File('${dir.path}/price_images.tsv').writeAsStringSync(_buildPriceImagesTsv(products));

  final fieldCount = products.fold<int>(0, (sum, p) => sum + p.fields.length);
  final priceCount = products.fold<int>(0, (sum, p) => sum + p.fields.fold<int>(0, (n, f) => n + f.priceImages.length));
  stdout.writeln('Done: ${products.length} products, $fieldCount fields, $priceCount price images -> ${dir.path}');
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

  final fullEn = (en['name'] as String? ?? '').trim();
  final fullRu = (ru['name'] as String? ?? '').trim();
  final fallbackName = fullEn.split('|').first.trim();
  final name = meta?.name ?? (fallbackName.isEmpty ? fullRu.split('|').first.trim() : fallbackName);
  final category = meta?.category ?? 'Mobile Game';

  final descriptionRu = _cleanDescription(
    ru['info'] as String? ?? '',
    ru['add_info'] as String? ?? '',
    'Дополнительная информация:',
  );
  var descriptionEng = _cleanDescription(
    en['info'] as String? ?? '',
    en['add_info'] as String? ?? '',
    'Additional information:',
  );
  if (descriptionEng.isEmpty) {
    stderr.writeln('WARNING: $id has no English description, falling back to Russian');
    descriptionEng = descriptionRu;
  }

  return _Product(
    digisellerId: id,
    name: name,
    descriptionRu: descriptionRu,
    descriptionEng: descriptionEng,
    shortDescriptionRu: meta?.shortRu ?? _shortDescription(fullRu, name),
    shortDescriptionEng: meta?.shortEn ?? _shortDescription(fullEn, name),
    category: category,
    adPrice: _adPrice(id, ru, en),
    fields: _buildFields(id, ru, en),
  );
}

String _adPrice(String id, Map<String, dynamic> ru, Map<String, dynamic> en) {
  if (ru['collection'] == 'unit') {
    final amount = _asNum((ru['prices_unit'] as Map?)?['unit_amount']);
    if (amount == null || amount <= 0) throw StateError('Unit product $id has no prices_unit.unit_amount');
    return _formatNumber(amount);
  }

  final base = _asNum(((ru['prices'] as Map?)?['initial'] as Map?)?['RUB']);
  if (base == null) throw StateError('Product $id has no prices.initial.RUB');

  num? lowest;
  for (final option in (en['options'] as List? ?? const [])) {
    final o = option as Map<String, dynamic>;
    if (o['type'] != 'radio') continue;
    for (final variant in (o['variants'] as List? ?? const [])) {
      final v = variant as Map<String, dynamic>;
      if ((v['visible'] ?? 1) == 0) continue;
      final price = _roundPrice(base + (_asNum(v['modify_value']) ?? 0));
      if (lowest == null || price < lowest) lowest = price;
    }
  }
  return _formatPrice(lowest ?? base);
}

List<_Field> _buildFields(String id, Map<String, dynamic> ru, Map<String, dynamic> en) {
  final fields = <_Field>[];
  var order = 0;
  final base = _asNum(((ru['prices'] as Map?)?['initial'] as Map?)?['RUB']);
  final ruOptions = <String, Map<String, dynamic>>{};
  for (final option in (ru['options'] as List? ?? const [])) {
    final map = (option as Map).cast<String, dynamic>();
    ruOptions[map['id'].toString()] = map;
  }

  for (final option in (en['options'] as List? ?? const [])) {
    final o = option as Map<String, dynamic>;
    final type = o['type'] as String;
    final label = (o['label'] as String).trim();
    final ruOption = ruOptions[o['id'].toString()];
    final labelRu = ((ruOption?['label'] as String?) ?? label).trim();
    final descriptionEng = _cleanNullable(o['comment'] as String?);
    final descriptionRu = _cleanNullable(ruOption?['comment'] as String?);
    final variants = ((o['variants'] as List?) ?? const [])
        .cast<Map<String, dynamic>>()
        .where((v) => (v['visible'] ?? 1) != 0)
        .toList();

    switch (type) {
      case 'checkbox':
        continue;
      case 'text':
        fields.add(
          _Field(
            order: order,
            fieldName: label,
            fieldNameRu: labelRu,
            isPriceImage: false,
            handler: 'InputField',
            descriptionRu: descriptionRu,
            descriptionEng: descriptionEng,
            inputList: [_FieldInputItem(value: label, valueRu: labelRu, order: 0)],
            priceImages: const [],
          ),
        );
      case 'select':
        final inputs = <_FieldInputItem>[];
        var inputOrder = 0;
        for (final v in variants) {
          final text = (v['text'] as String).trim();
          inputs.add(_FieldInputItem(value: text, valueRu: _ruVariantText(ruOption, v), order: inputOrder));
          inputOrder += 10;
        }
        fields.add(
          _Field(
            order: order,
            fieldName: label,
            fieldNameRu: labelRu,
            isPriceImage: false,
            handler: 'DropdownList',
            descriptionRu: descriptionRu,
            descriptionEng: descriptionEng,
            inputList: inputs,
            priceImages: const [],
          ),
        );
      case 'radio':
        if (base == null) throw StateError('Product $id has a radio option but no prices.initial.RUB');
        final inputs = <_FieldInputItem>[];
        final prices = <_PriceImageRow>[];
        var inputOrder = 0;
        for (final v in variants) {
          final text = (v['text'] as String).trim();
          if (prices.any((p) => p.nominal == text)) throw StateError('Product $id has duplicate variant "$text"');
          inputs.add(_FieldInputItem(value: text, valueRu: _ruVariantText(ruOption, v), order: inputOrder));
          prices.add(
            _PriceImageRow(
              nominal: text,
              value: _formatPrice(_roundPrice(base + (_asNum(v['modify_value']) ?? 0))),
            ),
          );
          inputOrder += 10;
        }
        fields.add(
          _Field(
            order: order,
            fieldName: label,
            fieldNameRu: labelRu,
            isPriceImage: true,
            handler: 'RadioList',
            descriptionRu: descriptionRu,
            descriptionEng: descriptionEng,
            inputList: inputs,
            priceImages: prices,
          ),
        );
      default:
        throw StateError('Product $id has unsupported option type "$type"');
    }
    order += 10;
  }

  if (ru['collection'] == 'unit') {
    final unitPrice = _asNum((ru['units'] as Map?)?['price']);
    if (unitPrice == null || unitPrice <= 0) throw StateError('Unit product $id has no units.price');
    final ruUnitName = ((ru['prices_unit'] as Map?)?['unit_name'] as String?)?.trim();
    final enUnitName = ((en['prices_unit'] as Map?)?['unit_name'] as String?)?.trim();
    final fieldName = (_unitLabelEnOverrides[id] ?? enUnitName ?? ruUnitName ?? '').trim();
    final fieldNameRu = (ruUnitName ?? fieldName).trim();
    if (fieldName.isEmpty) throw StateError('Unit product $id has no unit name');
    fields.add(
      _Field(
        order: order,
        fieldName: fieldName,
        fieldNameRu: fieldNameRu,
        isPriceImage: true,
        handler: 'InputField',
        descriptionRu: null,
        descriptionEng: null,
        inputList: [_FieldInputItem(value: fieldName, valueRu: fieldNameRu, order: 0)],
        priceImages: [_PriceImageRow(nominal: fieldName, value: _formatNumber(unitPrice))],
      ),
    );
  }

  return fields;
}

String _ruVariantText(Map<String, dynamic>? ruOption, Map<String, dynamic> enVariant) {
  final target = enVariant['value'].toString();
  for (final variant in ((ruOption?['variants'] as List?) ?? const [])) {
    final v = variant as Map<String, dynamic>;
    if (v['value'].toString() == target) return (v['text'] as String).trim();
  }
  return (enVariant['text'] as String).trim();
}

num? _asNum(dynamic value) => value is num ? value : (value is String ? num.tryParse(value) : null);

num _roundPrice(num value) {
  final rounded = (value * 100).round() / 100;
  return rounded == rounded.truncate() ? rounded.truncate() : rounded;
}

String _formatPrice(num value) {
  final rounded = _roundPrice(value);
  return rounded == rounded.truncate() ? rounded.truncate().toString() : rounded.toString();
}

String _formatNumber(num value) {
  var text = ((value * 1000).round() / 1000).toStringAsFixed(3);
  text = text.replaceFirst(RegExp(r'0+$'), '');
  if (text.endsWith('.')) text = text.substring(0, text.length - 1);
  return text;
}

String _shortDescription(String fullTitle, String name) {
  final tokens = fullTitle.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
  final nameTokens = name.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
  var matched = 0;
  while (matched < tokens.length &&
      matched < nameTokens.length &&
      _normalizeToken(tokens[matched]) == _normalizeToken(nameTokens[matched])) {
    matched++;
  }
  if (matched == 0) return fullTitle.trim();
  final rest = tokens.skip(matched).join(' ').replaceFirst(RegExp(r'^[|/\-*:,\s]+'), '');
  return rest.trim();
}

String _normalizeToken(String token) => token.toLowerCase().replaceAll('ё', 'е').replaceAll(RegExp(r'[^a-zа-я0-9@]+'), '');

String _cleanDescription(String info, String addInfo, String extraLabel) {
  final main = _stripHtml(info);
  final extra = _stripHtml(addInfo);
  return extra.isEmpty ? main : '$main $extraLabel $extra';
}

String? _cleanNullable(String? html) {
  if (html == null) return null;
  final text = _stripHtml(html);
  return text.isEmpty ? null : text;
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
  final priceNumber = RegExp(r'^\d+(\.\d+)?$');
  for (final p in products) {
    final tag = '${p.digisellerId} ${p.name}';
    if (p.name.isEmpty) errors.add('$tag: empty name');
    if (p.descriptionRu.isEmpty) errors.add('$tag: empty description_ru');
    if (p.descriptionEng.isEmpty) errors.add('$tag: empty description_eng');
    if (p.shortDescriptionRu.isEmpty) errors.add('$tag: empty short_description_ru');
    if (p.shortDescriptionEng.isEmpty) errors.add('$tag: empty short_description_eng');
    if (!priceNumber.hasMatch(p.adPrice) || double.parse(p.adPrice) <= 0) errors.add('$tag: bad ad_price ${p.adPrice}');
    if (!_categories.contains(p.category)) errors.add('$tag: bad category ${p.category}');
    if (RegExp(r'<[^>]+>').hasMatch(p.descriptionRu) || RegExp(r'<[^>]+>').hasMatch(p.descriptionEng)) {
      errors.add('$tag: HTML left in description');
    }
    if (p.fields.isEmpty) errors.add('$tag: no fields');
    if (p.fields.where((f) => f.isPriceImage).length != 1) errors.add('$tag: needs exactly one price field');

    for (final f in p.fields) {
      final ftag = '$tag / ${f.fieldName}';
      if (f.fieldName.isEmpty) errors.add('$ftag: empty field_name');
      if (f.fieldNameRu.isEmpty) errors.add('$ftag: empty field_name_ru');
      if (f.inputList.isEmpty) errors.add('$ftag: empty input list');
      if (f.handler == 'DropdownList' && f.isPriceImage) errors.add('$ftag: dropdown must not be a price field');
      if (!f.isPriceImage && f.priceImages.isNotEmpty) errors.add('$ftag: non-price field has price images');

      switch (f.handler) {
        case 'InputField':
          if (f.inputList.length != 1 || f.inputList.first.value != f.fieldName) {
            errors.add('$ftag: input field list must contain exactly the field name');
          }
          if (f.isPriceImage) {
            if (f.priceImages.length != 1 || f.priceImages.first.nominal != f.fieldName) {
              errors.add('$ftag: price input field needs one price image named after the field');
            } else if (!priceNumber.hasMatch(f.priceImages.first.value) || double.parse(f.priceImages.first.value) <= 0) {
              errors.add('$ftag: bad linear price ${f.priceImages.first.value}');
            }
          }
        case 'DropdownList':
          if (f.inputList.isEmpty) errors.add('$ftag: dropdown needs options');
        case 'RadioList':
          if (!f.isPriceImage || f.priceImages.isEmpty) {
            errors.add('$ftag: radio must be a price field with images');
          } else {
            if (f.priceImages.length != f.inputList.length) errors.add('$ftag: price images and options differ');
            final values = f.inputList.map((i) => i.value).toSet();
            for (final image in f.priceImages) {
              if (!values.contains(image.nominal)) errors.add('$ftag: price image "%${image.nominal}" missing from options');
              if (!priceNumber.hasMatch(image.value) || double.parse(image.value) <= 0) {
                errors.add('$ftag: bad price ${image.value}');
              }
            }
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

String _nq(String? value) => value == null ? 'NULL' : _q(value);

String _buildSql(List<_Product> products, Map<String, String> productIds, Uuid uuid) {
  final b = StringBuffer()
    ..writeln('-- Generated by tool/scrape_digiseller.dart (seller_id=$_sellerId)')
    ..writeln('-- Paste into Supabase Dashboard -> SQL Editor, or run through the Supabase MCP.')
    ..writeln('-- To replace existing catalog data, run this first: TRUNCATE public.product CASCADE;')
    ..writeln('BEGIN;')
    ..writeln();

  for (final p in products) {
    final pid = productIds[p.digisellerId]!;
    b
      ..writeln('-- Digiseller ID: ${p.digisellerId} | ${p.name}')
      ..writeln(
        'INSERT INTO public.product '
        '(id, name, description_ru, description_eng, short_description_ru, short_description_eng, image_url, category, ad_price)',
      )
      ..writeln(
        'VALUES (${_q(pid)}, ${_q(p.name)}, ${_q(p.descriptionRu)}, ${_q(p.descriptionEng)}, '
        '${_q(p.shortDescriptionRu)}, ${_q(p.shortDescriptionEng)}, ${_q(p.imageUrl)}, ${_q(p.category)}, ${_q(p.adPrice)});',
      )
      ..writeln();

    final fieldIds = <_Field, String>{};
    for (final f in p.fields) {
      fieldIds[f] = uuid.v4();
    }

    b
      ..writeln(
        'INSERT INTO public.product_field '
        '(id, product_id, order_to_display, field_name, field_name_ru, is_price_image, handler, '
        'field_description_ru, field_description_eng)',
      )
      ..writeln('VALUES');
    final fieldRows = p.fields.map((f) {
      return '  (${_q(fieldIds[f]!)}, ${_q(pid)}, ${f.order}, ${_q(f.fieldName)}, ${_q(f.fieldNameRu)}, '
          '${f.isPriceImage}, ${_q(f.handler)}, ${_nq(f.descriptionRu)}, ${_nq(f.descriptionEng)})';
    });
    b
      ..writeln('${fieldRows.join(',\n')};')
      ..writeln();

    final withInputs = p.fields.where((f) => f.inputList.isNotEmpty).toList();
    if (withInputs.isNotEmpty) {
      b
        ..writeln(
          'INSERT INTO public.field_input_list (id, product_field_id, value, value_ru, order_to_display)',
        )
        ..writeln('VALUES');
      final inputRows = <String>[];
      for (final f in withInputs) {
        for (final item in f.inputList) {
          inputRows.add(
            '  (${_q(uuid.v4())}, ${_q(fieldIds[f]!)}, ${_q(item.value)}, ${_q(item.valueRu)}, ${item.order})',
          );
        }
      }
      b
        ..writeln('${inputRows.join(',\n')};')
        ..writeln();
    }

    final withPrices = p.fields.where((f) => f.priceImages.isNotEmpty).toList();
    if (withPrices.isNotEmpty) {
      b
        ..writeln('INSERT INTO public.price_image (id, product_field_id, nominal, value)')
        ..writeln('VALUES');
      final priceRows = <String>[];
      for (final f in withPrices) {
        for (final image in f.priceImages) {
          priceRows.add(
            '  (${_q(uuid.v4())}, ${_q(fieldIds[f]!)}, ${_q(image.nominal)}, ${_q(image.value)})',
          );
        }
      }
      b
        ..writeln('${priceRows.join(',\n')};')
        ..writeln();
    }
  }

  b.writeln('COMMIT;');
  return b.toString();
}

String _tsv(String value) => value.replaceAll(RegExp(r'[\t\r\n]+'), ' ');

String _buildProductsTsv(List<_Product> products, Map<String, String> productIds) {
  final b = StringBuffer()
    ..writeln(
      'id\tname\tdescription_ru\tdescription_eng\tshort_description_ru\tshort_description_eng\timage_url\tcategory\tad_price',
    );
  for (final p in products) {
    b.writeln(
      [
        productIds[p.digisellerId],
        p.name,
        p.descriptionRu,
        p.descriptionEng,
        p.shortDescriptionRu,
        p.shortDescriptionEng,
        p.imageUrl,
        p.category,
        p.adPrice,
      ].map((v) => _tsv('$v')).join('\t'),
    );
  }
  return b.toString();
}

String _buildFieldsTsv(List<_Product> products, Map<String, String> productIds) {
  final b = StringBuffer()
    ..writeln(
      'productId\torder_to_display\tfield_name\tfield_name_ru\tis_price_image\thandler\tfield_description_ru\tfield_description_eng',
    );
  for (final p in products) {
    for (final f in p.fields) {
      b.writeln(
        [
          productIds[p.digisellerId],
          f.order,
          f.fieldName,
          f.fieldNameRu,
          f.isPriceImage,
          f.handler,
          f.descriptionRu ?? '',
          f.descriptionEng ?? '',
        ].map((v) => _tsv('$v')).join('\t'),
      );
    }
  }
  return b.toString();
}

String _buildInputListTsv(List<_Product> products) {
  final b = StringBuffer()..writeln('productId\tfieldName\tvalue\tvalue_ru\torder_to_display');
  for (final p in products) {
    for (final f in p.fields) {
      for (final item in f.inputList) {
        b.writeln(
          [p.digisellerId, f.fieldName, item.value, item.valueRu, item.order].map((v) => _tsv('$v')).join('\t'),
        );
      }
    }
  }
  return b.toString();
}

String _buildPriceImagesTsv(List<_Product> products) {
  final b = StringBuffer()..writeln('productId\tfieldName\tnominal\tvalue');
  for (final p in products) {
    for (final f in p.fields) {
      for (final image in f.priceImages) {
        b.writeln([p.digisellerId, f.fieldName, image.nominal, image.value].map(_tsv).join('\t'));
      }
    }
  }
  return b.toString();
}
