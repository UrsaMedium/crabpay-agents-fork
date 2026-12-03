import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_fields_model.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/admin_views/add_complete_product_and_field_data/bloc/admin_bloc.dart';
import 'package:crabpay/views/main_screen/_sub/admin_views/add_complete_product_and_field_data/bloc/admin_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class DataOverviewView extends StatelessWidget {
  const DataOverviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final Product? appProduct = context.read<AdminBloc>().state.appProduct;
    final List<ProductField>? appProductFields = context.read<AdminBloc>().state.appProductFields;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (GoRouter.of(context).canPop()) {
              context.pop();
            }
          },
          icon: Icon(Icons.arrow_back),
        ),
      ),
      body: !(appProductFields != null && appProduct != null)
          ? Text(context.l10n.noData)
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _productOverview(context, appProduct),
                    _fieldsOverview(context, appProductFields),
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 32.0,
                        right: 32.0,
                        top: 8,
                        bottom: 32,
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.appColorScheme.primary,
                          foregroundColor: context.appColorScheme.onPrimary,
                          minimumSize: Size(double.infinity, 50),
                        ),
                        onPressed: () {
                          context.read<AdminBloc>().add(
                            AdminEventPushesData(context: context),
                          );
                        },
                        child: Text(context.l10n.sendData),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

Widget _fieldsOverview(
  BuildContext context,
  List<ProductField> appProductFields,
) {
  List<Widget> fields = [];
  for (var field in appProductFields) {
    fields.add(
      Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(30),
        ),
        color: context.appColorScheme.onPrimaryFixedVariant,
        child: Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 16, top: 8, right: 6),
          child: Column(
            children: [
              Card(
                elevation: 7,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 2,
                  ),
                  child: Text(context.l10n.fieldName(field.fieldName)),
                ),
              ),
              Column(
                spacing: 8,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Row(
                        mainAxisAlignment: .spaceBetween,
                        children: [
                          Text(context.l10n.handler),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 180),
                            child: Text(field.handler),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Row(
                        mainAxisAlignment: .spaceBetween,
                        children: [
                          Text(context.l10n.attributes),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 180),
                            child: Text("${field.priceImages}"),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // TODO(admin): show field.fieldInputList/priceImages instead of the removed expectedData.
                  // Card(
                  //   child: Padding(
                  //     padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  //     child: Row(
                  //       mainAxisAlignment: .spaceBetween,
                  //       children: [
                  //         Text(context.l10n.expectedData),
                  //         ConstrainedBox(
                  //           constraints: const BoxConstraints(maxWidth: 180),
                  //           child: Text("${field.expectedData}"),
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                  // TODO(admin): show field.orderToDisplay instead of the removed order getter.
                  // Card(
                  //   child: Padding(
                  //     padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  //     child: Row(
                  //       mainAxisAlignment: .spaceBetween,
                  //       children: [
                  //         Text(context.l10n.order),
                  //         ConstrainedBox(
                  //           constraints: const BoxConstraints(maxWidth: 180),
                  //           child: Text("${field.order}"),
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(30),
      ),
      color: context.appColorScheme.onPrimaryFixed,
      child: Padding(
        padding: const EdgeInsets.only(left: 6, bottom: 16, top: 8, right: 6),
        child: Column(
          children: [
            Card(
              elevation: 7,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 2,
                ),
                child: Text(context.l10n.productData),
              ),
            ),
            ...fields,
          ],
        ),
      ),
    ),
  );
}

Widget _productOverview(BuildContext context, Product appProduct) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(30),
      ),
      color: context.appColorScheme.onPrimaryFixedVariant,
      child: Padding(
        padding: const EdgeInsets.only(left: 6, bottom: 16, top: 8, right: 6),
        child: Column(
          children: [
            Card(
              elevation: 7,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 2,
                ),
                child: Text(context.l10n.productData),
              ),
            ),
            Column(
              spacing: 8,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        Text(context.l10n.name),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 180),
                          child: Text(appProduct.name),
                        ),
                      ],
                    ),
                  ),
                ),
                // TODO(admin): use appProduct.imageUrl instead of the removed image getter.
                // Card(
                //   child: Padding(
                //     padding: const EdgeInsets.symmetric(horizontal: 8.0),
                //     child: Row(
                //       mainAxisAlignment: .spaceBetween,
                //       children: [
                //         Text(context.l10n.imageUrl),
                //         ConstrainedBox(
                //           constraints: const BoxConstraints(maxWidth: 180),
                //           child: Text(appProduct.image),
                //         ),
                //       ],
                //     ),
                //   ),
                // ),
                // TODO(admin): use appProduct.descriptionRu/descriptionEng instead of the removed description getter.
                // Card(
                //   child: Padding(
                //     padding: const EdgeInsets.symmetric(horizontal: 8.0),
                //     child: Row(
                //       mainAxisAlignment: .spaceBetween,
                //       children: [
                //         Text(context.l10n.description),
                //         ConstrainedBox(
                //           constraints: const BoxConstraints(maxWidth: 180),
                //           child: Text(appProduct.description),
                //         ),
                //       ],
                //     ),
                //   ),
                // ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
