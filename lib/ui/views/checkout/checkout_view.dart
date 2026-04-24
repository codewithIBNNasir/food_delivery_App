import 'package:dinedrop/core/constants/currency_constants.dart';
import 'package:dinedrop/ui/widgets/app_widgets.dart';
import 'package:dinedrop/viewmodels/checkout_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class CheckoutView extends StatelessWidget {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<CheckoutViewModel>.reactive(
      viewModelBuilder: CheckoutViewModel.new,
      onViewModelReady: (model) => model.initialise(),
      builder: (context, model, child) => ScreenScaffold(
        title: 'Checkout',
        showBackButton: true,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            GlassPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle('Customer Information'),
                  const SizedBox(height: 14),
                  TextField(
                    controller: model.nameController,
                    decoration: const InputDecoration(
                      hintText: 'Full name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: model.contactController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      hintText: 'Contact number',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: model.addressController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Delivery address',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: model.extraInfoController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Extra information (optional)',
                      prefixIcon: Icon(Icons.note_alt_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: model.tipController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'Tip amount (optional)',
                      prefixIcon: Icon(Icons.volunteer_activism_outlined),
                    ),
                  ),
                ],
              ),
            ),     
            const SizedBox(height: 20),
            const SectionTitle('Payment'),
            const SizedBox(height: 12),
            ...const [
              'Cash on Delivery',
              'EasyPaisa',
              'JazzCash',
            ].map(
              (method) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ChoiceChip(
                  label: Text(method),
                  selected: model.selectedPayment == method,
                  onSelected: (_) => model.selectPayment(method),
                ),
              ),
            ),
            const SizedBox(height: 24),
            GlassPanel(
              child: Column(
                children: [
                  _summaryRow('Order total', CurrencyConstants.format(model.total)),
                  _summaryRow('Tip', CurrencyConstants.format(model.tipAmount)),
                  const Divider(),
                  _summaryRow(
                    'Payable now',
                    CurrencyConstants.format(model.grandTotal),
                    isBold: true,
                  ),
                ],
              ),
            ),
            if (model.errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  model.errorMessage!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onErrorContainer,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            PremiumButton(
              label: 'Confirm Order',
              isLoading: model.isBusy,
              onPressed: !model.canConfirm
                  ? null
                  : model.confirmOrder,
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label),
          const Spacer(),
          Text(
            value,
            style: TextStyle(fontWeight: isBold ? FontWeight.w800 : FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
