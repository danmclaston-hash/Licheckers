import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../i18n.dart';
import 'wallet_api.dart';

/// A complete mobile money number: country, network and phone number.
class MobileMoney {
  final WalletCountry country;
  final Network network;

  /// With the calling code: "256772123456".
  final String number;
  const MobileMoney(this.country, this.network, this.number);
}

/// Country, then number, then network, the way people know their number.
/// In countries where the first digits show the network, it is chosen by
/// itself. Used for adding money and for the payout details.
class MobileMoneyField extends StatefulWidget {
  final List<WalletCountry> countries;

  /// Fill in what is already saved.
  final String? country, network, number;

  /// The number when it is complete and right, otherwise null.
  final ValueChanged<MobileMoney?> onChanged;
  const MobileMoneyField(
      {super.key,
      required this.countries,
      required this.onChanged,
      this.country,
      this.network,
      this.number});

  @override
  State<MobileMoneyField> createState() => _MobileMoneyFieldState();
}

class _MobileMoneyFieldState extends State<MobileMoneyField> {
  late WalletCountry _country = widget.countries
          .where((c) => c.open && c.code == widget.country)
          .firstOrNull ??
      widget.countries.firstWhere((c) => c.open);
  late String? _network = widget.network;
  late final _phone = TextEditingController(
      text: widget.number == null ? '' : _country.local(widget.number!));
  bool _left = false; // show errors only after the player has left the field

  @override
  void initState() {
    super.initState();
    if (widget.number != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _tell());
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  /// The network the number itself points to, if any.
  Network? get _byNumber => _country.networkOf(_phone.text);

  void _tell() {
    final number = _country.number(_phone.text);
    final n = _country.networks.where((x) => x.id == _network && x.connected).firstOrNull;
    final fits = _byNumber == null || _byNumber!.id == _network;
    widget.onChanged(
        number == null || n == null || !fits ? null : MobileMoney(_country, n, number));
  }

  void _typed(String _) {
    setState(() {
      final n = _byNumber;
      if (n != null && n.connected) _network = n.id;
    });
    _tell();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = Theme.of(context).colorScheme;
    final wrong = _byNumber != null && _network != null && _byNumber!.id != _network;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      DropdownButtonFormField<String>(
        initialValue: _country.code,
        isExpanded: true,
        decoration: InputDecoration(labelText: l.country, border: const OutlineInputBorder()),
        items: [
          for (final c in widget.countries)
            DropdownMenuItem(
              value: c.code,
              enabled: c.open,
              child: Text(
                '${countryName(l, c.code)} \u2066+${c.dial}\u2069${c.open ? '' : ' (${l.opensLater})'}',
                style: c.open ? null : TextStyle(color: s.onSurfaceVariant),
              ),
            ),
        ],
        onChanged: (code) {
          setState(() {
            _country = widget.countries.firstWhere((c) => c.code == code);
            _network = null;
          });
          _tell();
        },
      ),
      const SizedBox(height: 12),
      Focus(
        onFocusChange: (on) {
          if (!on) setState(() => _left = true);
        },
        child: TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
            LengthLimitingTextInputFormatter(18),
          ],
          onChanged: _typed,
          decoration: InputDecoration(
            labelText: l.phoneNumber,
            prefixText: '+${_country.dial} ',
            hintText: '7XX XXX XXX',
            errorText: _left && _phone.text.isNotEmpty && _country.number(_phone.text) == null
                ? l.badNumber
                : wrong
                    ? l.wrongNetwork(networkName(l, _byNumber!.id))
                    : null,
            border: const OutlineInputBorder(),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Text(l.network, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 6),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final n in _country.networks)
          ChoiceChip(
            label: Text(n.connected
                ? networkName(l, n.id)
                : '${networkName(l, n.id)} (${l.opensLater})'),
            selected: _network == n.id,
            onSelected: n.connected
                ? (_) {
                    setState(() => _network = n.id);
                    _tell();
                  }
                : null,
          ),
      ]),
    ]);
  }
}
