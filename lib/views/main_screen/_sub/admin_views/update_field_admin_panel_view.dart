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
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';

class UpdateFieldAdminPanelView extends StatefulWidget {
  static final routeName = AppRoutes.updateField.path;
  final String? fieldId;
  final String? productId;
  const UpdateFieldAdminPanelView({
    super.key,
    required this.fieldId,
    required this.productId,
  });

  @override
  State<UpdateFieldAdminPanelView> createState() => _UpdateFieldAdminPanelViewState();
}

class _UpdateFieldAdminPanelViewState extends State<UpdateFieldAdminPanelView> {
  ProductField? _currentField;
  final TextEditingController _fieldName = TextEditingController();
  final TextEditingController _fieldOrder = TextEditingController();

  @override
  void initState() {
    if (widget.fieldId == null || widget.productId == null) {
      Fluttertoast.showToast(msg: context.l10n.failedToPassFieldData);
      context.pop();
    }
    _currentField = context.read<DatabaseBloc>().state.cachedProductFields![widget.productId]?.firstWhere(
      (element) => element.id == widget.fieldId,
    );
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
                                context.go(AppRoutes.home.path);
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
                    Column(
                      spacing: 16,
                      crossAxisAlignment: .center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            context.l10n.editField(widget.fieldId ?? ''),
                          ),
                        ),
                        Container(
                          color: context.appColorScheme.surfaceContainerHigh,
                          child: Column(
                            children: [
                              Divider(thickness: 3),
                              Text(
                                context.l10n.fieldNameOg(_currentField?.fieldName ?? ''),
                              ),
                              TextField(
                                controller: _fieldName,
                                onChanged: (value) => setState(() {}),
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: .circular(30),
                                  ),
                                ),
                              ),
                              Text(context.l10n.theNameWillBe(_fieldName.text)),
                            ],
                          ),
                        ),
                        Container(
                          color: context.appColorScheme.surfaceContainerHigh,
                          child: Column(
                            children: [
                              Divider(thickness: 3),
                              // TODO(admin): use _currentField?.orderToDisplay once re-enabled.
                              // Text(
                              //   context.l10n.orderOfTheFieldOg(_currentField?.order.toString() ?? ''),
                              // ),
                              Text(context.l10n.mustBeInteger),
                              TextField(
                                controller: _fieldOrder,
                                onChanged: (value) => setState(() {}),
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: .circular(30),
                                  ),
                                ),
                              ),
                              Text(context.l10n.theOrderWillBe(_fieldOrder.text)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: BlocBuilder<DatabaseBlocAdmin, DatabaseStateAdmin>(
                        builder: (context, state) {
                          return ElevatedButton(
                            onPressed: () {
                              if (state.states != DatabaseStatesAdmin.dbLoading) {
                                // TODO(admin): rebuild ProductField with orderToDisplay/fieldNameRu
                                // and map the old expectedData onto fieldInputList/priceImages.
                                // final order = int.tryParse(_fieldOrder.text.trim()) ?? _currentField!.order;
                                // final fieldName = _fieldName.text.trim() != ''
                                //     ? _fieldName.text.trim()
                                //     : _currentField!.fieldName;
                                //
                                // final newField = ProductField(
                                //   id: _currentField!.id,
                                //   productId: _currentField!.productId,
                                //   order: order,
                                //   fieldName: fieldName,
                                //   handler: _currentField!.handler,
                                //   isPriceImage: _currentField!.isPriceImage,
                                //   priceImages:
                                //       _currentField!.handler == 'InputField' &&
                                //           _currentField!.isPriceImage &&
                                //           _fieldName.text.trim() != ''
                                //       ? {
                                //           fieldName: _currentField!.priceImages!.values.first,
                                //         }
                                //       : _currentField!.priceImages,
                                //   expectedData: _currentField!.handler == 'InputField'
                                //       ? [_currentField!.fieldName]
                                //       : _currentField!.expectedData,
                                // );
                                // context.read<DatabaseBlocAdmin>().add(
                                //   DatabaseEventUpdateProductFieldAdmin(
                                //     field: newField,
                                //   ),
                                // );
                                Fluttertoast.showToast(
                                  msg: context.l10n.happilyEverAfter,
                                );
                                context.go(AppRoutes.home.path);
                              } else {
                                Fluttertoast.showToast(msg: 'Failed');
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
}
