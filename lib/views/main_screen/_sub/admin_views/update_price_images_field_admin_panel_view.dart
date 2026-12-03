import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/backend/admin/admin_database/admin_db_inner_circle/admin_database_bloc/admin_database_bloc.dart';
import 'package:crabpay/core/backend/admin/admin_database/admin_db_inner_circle/admin_database_bloc/admin_database_event.dart';
import 'package:crabpay/core/backend/admin/admin_database/admin_db_inner_circle/admin_database_bloc/admin_database_state.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_fields_model.dart';
import 'package:crabpay/core/backend/database/general_db/db_inner_circle/database_bloc/database_bloc.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/core/app_routes/app_routes.dart';
import 'package:crabpay/views/custom_ui_elements/dialogs/on_database_item_delete_dialog.dart';
import 'package:flutter/material.dart';
// TODO(admin): restore when the price-image input loop is re-enabled (FilteringTextInputFormatter).
// import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';

class UpdatePriceImagesFieldAdminPanelView extends StatefulWidget {
  static final routeName = AppRoutes.updatePriceImages.name;
  final String? fieldId;
  final String? productId;
  const UpdatePriceImagesFieldAdminPanelView({
    super.key,
    required this.fieldId,
    required this.productId,
  });

  @override
  State<UpdatePriceImagesFieldAdminPanelView> createState() => _UpdatePriceImagesFieldAdminPanelViewState();
}

class _UpdatePriceImagesFieldAdminPanelViewState extends State<UpdatePriceImagesFieldAdminPanelView> {
  ProductField? _currentField;
  // TODO(admin): restore when the price-image input/controllers flow is re-enabled.
  // Map<String, TextEditingController>? _textEditingControllers;

  @override
  void initState() {
    if (widget.fieldId == null || widget.productId == null) {
      Fluttertoast.showToast(msg: context.l10n.failedToPassFieldData);
      context.pop();
    }
    _currentField = context.read<DatabaseBloc>().state.cachedProductFields![widget.productId]?.firstWhere(
      (element) => element.id == widget.fieldId,
    );

    // TODO(admin): restore controller setup when the price-image flow is re-enabled.
    // if (_currentField != null) {
    //   if (_currentField!.isPriceImage) {
    //     _textEditingControllers = _createTextEditingControllers();
    //   }
    // }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        !Navigator.of(context).canPop() ? context.go(AppRoutes.support.path) : context.pop();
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
          title: Text(context.l10n.adminPanel),
          actions: [
            if (_currentField != null)
              Padding(
                padding: const EdgeInsets.only(right: 20.0),
                child: BlocBuilder<DatabaseBlocAdmin, DatabaseStateAdmin>(
                  builder: (context, state) {
                    final bool beingLoaded = state.states == DatabaseStatesAdmin.dbLoading;
                    return Row(
                      children: [
                        Text(context.l10n.delete),
                        IconButton(
                          iconSize: 32,
                          onPressed: () async {
                            if (beingLoaded) {
                              Fluttertoast.showToast(
                                msg: context.l10n.pleaseWait,
                              );
                            } else {
                              final delete = await showOnDatabaseItemDelete(context) ?? false;
                              if (delete && context.mounted) {
                                Fluttertoast.showToast(
                                  msg: context.l10n.deleting,
                                );
                                context.read<DatabaseBlocAdmin>().add(
                                  DatabaseEventDeleteProductFieldAdmin(
                                    productField: _currentField!,
                                  ),
                                );
                              } else {
                                Fluttertoast.showToast(msg: 'phew');
                              }
                            }
                          },
                          icon: beingLoaded
                              ? CircularProgressIndicator()
                              : Icon(
                                  Icons.delete_forever_rounded,
                                  color: context.appColorScheme.errorContainer,
                                ),
                        ),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: _currentField != null
              ? ListView(
                  children: [
                    if (_currentField != null)
                      if (_currentField!.isPriceImage)
                        Padding(
                          padding: const EdgeInsets.only(top: 16.0),
                          child: Container(
                            color: context.appColorScheme.surfaceContainerHigh,
                            child: Column(
                              children: [
                                Divider(thickness: 3),
                                Text(context.l10n.modifyPrices),
                                _everyPriceFunction(context),
                              ],
                            ),
                          ),
                        ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: BlocBuilder<DatabaseBlocAdmin, DatabaseStateAdmin>(
                        builder: (context, state) {
                          return ElevatedButton(
                            onPressed: () {
                              if (state.states != DatabaseStatesAdmin.dbLoading) {
                                // TODO(admin): rebuild ProductField with orderToDisplay and drop the
                                // removed expectedData (map onto fieldInputList/priceImages instead).
                                // Map<String, double>? priceImages;
                                // if (_currentField!.isPriceImage) {
                                //   priceImages = {};
                                //   for (var nominalName in _textEditingControllers!.keys) {
                                //     priceImages[nominalName] =
                                //         double.tryParse(
                                //           _textEditingControllers![nominalName]?.text ?? '-1',
                                //         ) ??
                                //         -1;
                                //   }
                                // }
                                // final newImageField = ProductField(
                                //   id: _currentField!.id,
                                //   productId: _currentField!.productId,
                                //   order: _currentField!.order,
                                //   fieldName: _currentField!.fieldName,
                                //   handler: _currentField!.handler,
                                //   isPriceImage: true,
                                //   priceImages: priceImages,
                                //   expectedData: _currentField!.handler == 'InputField'
                                //       ? [_currentField!.fieldName]
                                //       : _currentField!.expectedData,
                                // );
                                // context.read<DatabaseBlocAdmin>().add(
                                //   DatabaseEventUpdateProductFieldAdmin(
                                //     field: newImageField,
                                //   ),
                                // );
                                Fluttertoast.showToast(
                                  msg: context.l10n.happilyEverAfter,
                                );
                                context.go(AppRoutes.home.path);
                              } else {
                                Fluttertoast.showToast(msg: context.l10n.wait);
                              }
                            },
                            child: state.states != DatabaseStatesAdmin.dbLoading
                                ? Text(context.l10n.updateTheField)
                                : CircularProgressIndicator(),
                          );
                        },
                      ),
                    ),
                  ],
                )
              : Text(context.l10n.someErrorNoFieldFound),
        ),
      ),
    );
  }

  // TODO(admin): restore once the price-image controller flow is re-enabled.
  // Map<String, TextEditingController> _createTextEditingControllers() {
  //   Map<String, TextEditingController> result = {};
  //   for (var iamgePrice in _currentField!.expectedData!) {
  //     TextEditingController newController = TextEditingController();
  //     result[iamgePrice] = newController;
  //   }
  //   return result;
  // }

  List<Widget> _priceRangeListWidgetGenerator() {
    List<Widget> result = [];
    _currentField!.priceImages = {};
    // TODO(admin): rebuild the price inputs from _currentField.priceImages/fieldInputList.
    // for (var aPriceImage in _currentField!.expectedData!) {
    //   _currentField!.priceImages![aPriceImage] = -1;
    //   result.add(
    //     Padding(
    //       padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8),
    //       child: Row(
    //         children: [
    //           Expanded(
    //             child: Padding(
    //               padding: const EdgeInsets.only(left: 16),
    //               child: Text(aPriceImage),
    //             ),
    //           ),
    //           Padding(
    //             padding: const EdgeInsets.only(right: 18, left: 8),
    //             child: SizedBox(
    //               height: 36,
    //               width: 125,
    //               child: TextField(
    //                 controller: _textEditingControllers![aPriceImage],
    //                 onChanged: (value) {
    //                   _currentField!.priceImages?[aPriceImage] =
    //                       double.tryParse(
    //                         _textEditingControllers![aPriceImage]?.text ?? '-1',
    //                       ) ??
    //                       -1;
    //                 },
    //                 keyboardType: .number,
    //                 inputFormatters: [
    //                   FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
    //                 ],
    //                 cursorHeight: 24,
    //                 decoration: InputDecoration(
    //                   border: OutlineInputBorder(
    //                     borderRadius: BorderRadius.circular(18),
    //                   ),
    //                   contentPadding: .symmetric(vertical: 2, horizontal: 4),
    //                 ),
    //               ),
    //             ),
    //           ),
    //         ],
    //       ),
    //     ),
    //   );
    // }
    return result;
  }

  Widget _everyPriceFunction(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ExpansionTile(
        childrenPadding: EdgeInsets.only(bottom: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(30),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(30),
        ),
        backgroundColor: context.appColorScheme.onPrimaryFixed,
        collapsedBackgroundColor: context.appColorScheme.onPrimaryFixedVariant,

        title: Text(_currentField!.fieldName),
        subtitle: Text(context.l10n.fillThePriceOptions),
        children: _priceRangeListWidgetGenerator(),
      ),
    );
  }
}
