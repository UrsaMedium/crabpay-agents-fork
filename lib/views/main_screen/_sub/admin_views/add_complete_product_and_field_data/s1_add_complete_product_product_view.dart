import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/core/backend/image_provider.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_event.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_state.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/admin_views/add_complete_product_and_field_data/bloc/admin_bloc.dart';
import 'package:crabpay/views/main_screen/_sub/admin_views/add_complete_product_and_field_data/bloc/admin_event.dart';
import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:crabpay/views/custom_ui_elements/dialogs/generic_dialog_text_input.dart' show showOnInputDialog;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_markdown_latex/flutter_markdown_latex.dart';
import 'package:markdown/markdown.dart' as md;

class AddCompleteProductProductView extends StatefulWidget {
  const AddCompleteProductProductView({super.key});

  @override
  State<AddCompleteProductProductView> createState() => _AddCompleteProductProductViewState();
}

class _AddCompleteProductProductViewState extends State<AddCompleteProductProductView> {
  String? _description;
  String? _imageUrl;
  String? _productNameUI;
  // String? _currency;
  final TextEditingController _currencyController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    context.read<DatabaseBloc>().add(DatabaseEventFetchAllCurrencies());
    super.initState();
  }

  void _refreshOnDescription(String value) {
    setState(() {
      _description = value;
      // _descriptionController = TextEditingController(text: value);
    });
  }

  @override
  void dispose() {
    _currencyController.dispose();
    super.dispose();
  }

  Product? _collectProduct() {
    if (_productNameUI != null && _imageUrl != null && _description != null
    // &&        _currency != null
    ) {
      // TODO(admin): rebuild Product with the refactored fields (imageUrl, adPrice,
      // descriptionRu/descriptionEng, shortDescriptionRu/shortDescriptionEng).
      // return Product(
      //   id: '',
      //   name: _productNameUI!,
      //   image: _imageUrl!,
      //   description: _description!,
      //   currencies: 'rubDefault',
      //   category: '',
      // );
      return null;
    } else {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        !Navigator.of(context).canPop() ? context.go(AppRoutes.home.path) : context.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () {
              if (GoRouter.of(context).canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.home.path);
              }
            },
            icon: Icon(Icons.arrow_back),
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                InkWell(
                  onTap: () async {
                    _imageUrl = await showOnInputDialog(context, context.l10n.imageUrl);
                    if (_imageUrl == '') _imageUrl = null;
                  },
                  child: Stack(
                    alignment: .center,
                    children: [
                      Image.asset(
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: MediaQuery.of(context).size.height * 0.3,
                        ImageUrl.placeholderAssetPath,
                        color: context.appColorScheme.error.withAlpha(50),
                        colorBlendMode: BlendMode.dstIn,
                      ),
                      Text('$_imageUrl'),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: TextButton(
                    onPressed: () async {
                      _productNameUI = await showOnInputDialog(
                        context,
                        context.l10n.productName,
                      );
                      if (_productNameUI == '') {
                        _productNameUI = null;
                      } else {
                        setState(() {});
                      }
                    },
                    child: Text(
                      context.l10n.productNameUi(_productNameUI ?? ''),
                      style: TextStyle(
                        backgroundColor: context.appColorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8, right: 8, bottom: 16),
                  child: BlocBuilder<DatabaseBloc, DatabaseState>(
                    builder: (context, state) {
                      bool enableCurreniesDropdownMenu = false;
                      final List<DropdownMenuEntry<String>> currencies = [];
                      if (state.states == DatabaseStates.currenciesFetched) {
                        enableCurreniesDropdownMenu = true;
                        for (var currencyTable in state.currencies!) {
                          currencies.add(
                            DropdownMenuEntry(
                              value: currencyTable.name,
                              label: context.l10n.fromCurrency(currencyTable.name),
                            ),
                          );
                        }
                      } else {
                        enableCurreniesDropdownMenu = false;
                      }
                      return DropdownMenu<String>(
                        enabled: enableCurreniesDropdownMenu,
                        expandedInsets: EdgeInsets.zero,
                        inputDecorationTheme: InputDecorationTheme(
                          filled: true,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide(
                              color: context.appColorScheme.primary,
                              width: 1,
                            ),
                          ),
                        ),
                        // onSelected: (value) => _currency = value,
                        controller: _currencyController,
                        dropdownMenuEntries: currencies,
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32.0,
                    vertical: 4,
                  ),
                  child: TextField(
                    controller: _descriptionController,
                    decoration: InputDecoration(border: OutlineInputBorder()),
                    onSubmitted: (value) {
                      if (value.trim() == '') {
                        _description = null;
                      }
                      _refreshOnDescription(value);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: MarkdownBody(
                    selectable: true,
                    data: '$_description',
                    builders: {'latex': LatexElementBuilder()},
                    extensionSet: md.ExtensionSet(
                      [LatexBlockSyntax()],
                      [LatexInlineSyntax()],
                    ),
                  ),
                ),
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: .end,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            if (GoRouter.of(context).canPop()) {
                              context.pop();
                            }
                          },
                          child: Text(context.l10n.back),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Product? collectedAppProduct = _collectProduct();
                            if (collectedAppProduct != null) {
                              context.read<AdminBloc>().add(
                                AdminEventSubmitsProduct(
                                  appProduct: collectedAppProduct,
                                ),
                              );
                              context.pushNamed(
                                AppRoutes.addProductFields.name,
                              );
                            } else {
                              Fluttertoast.showToast(
                                msg: context.l10n.notEnoughData,
                              );
                            }
                          },
                          child: Text(context.l10n.next),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            // TODO(admin): rebuild mock Product with refactored fields before re-enabling.
                            // Product collectedAppProduct = Product(
                            //   id: '',
                            //   name: 'PUBG mobile',
                            //   image: 'pubg',
                            //   description: 'Mock description',
                            //   currencies: 'rubDefault',
                            //   category: '',
                            // );
                            // context.read<AdminBloc>().add(
                            //   AdminEventPushProductEmidiatly(
                            //     context: context,
                            //     appProduct: collectedAppProduct,
                            //   ),
                            // );
                            // Product? collectedAppProduct = _collectProduct();
                            // if (collectedAppProduct != null) {
                            //   context.read<AdminBloc>().add(
                            //   AdminEventPushProductEmidiatly(
                            //     context: context,
                            //     appProduct: collectedAppProduct,
                            //   ),
                            // );
                            // }
                            context.pop();
                          },
                          child: Text(context.l10n.addImediatly),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {
                        // TODO(admin): rebuild mock Product with refactored fields before re-enabling.
                        // Product? collectedAppProduct = Product(
                        //   id: '',
                        //   name: 'Mock Name4',
                        //   image: ImageUrl.placeholderAssetPath,
                        //   description: 'Mock description',
                        //   currencies: 'rubDefault',
                        //   category: '',
                        // );
                        // context.read<AdminBloc>().add(
                        //   AdminEventSubmitsProduct(
                        //     appProduct: collectedAppProduct,
                        //   ),
                        // );
                        context.pushNamed(AppRoutes.addProductFields.name);
                      },
                      child: Text(context.l10n.mockData),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
