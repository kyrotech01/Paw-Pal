import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SellerWorkspace extends StatefulWidget {
  const SellerWorkspace({
    super.key,
    required this.client,
    required this.onProfile,
    required this.onNotifications,
  });

  final SupabaseClient client;
  final VoidCallback onProfile;
  final VoidCallback onNotifications;

  @override
  State<SellerWorkspace> createState() => _SellerWorkspaceState();
}

class _SellerWorkspaceState extends State<SellerWorkspace> {
  int _tab = 0;
  late Future<_SellerData> _data = _load();

  Future<_SellerData> _load() async {
    final user = widget.client.auth.currentUser;
    if (user == null) throw StateError('No account');
    final seller = await widget.client
        .from('seller_profiles')
        .select(
          'id,business_name,type,description,verification,city,state,pincode',
        )
        .eq('owner_id', user.id)
        .single();
    final id = seller['id'] as String;
    final results = await Future.wait([
      widget.client
          .from('pet_listings')
          .select(
            'id,title,status,city,purpose,listing_media(id,url,is_video,sort_order)',
          )
          .eq('seller_id', id)
          .order('created_at', ascending: false),
      widget.client
          .from('orders')
          .select('id,order_no,status,seller_payout,created_at')
          .eq('seller_id', id)
          .order('created_at', ascending: false),
      widget.client
          .from('listing_requests')
          .select('id,status,pet_listings!inner(seller_id)')
          .eq('pet_listings.seller_id', id)
          .eq('status', 'pending'),
      widget.client
          .from('seller_private')
          .select(
            'phone,whatsapp,address,pincode,gst_number,license_number,kyc_doc_url',
          )
          .eq('seller_id', id)
          .maybeSingle(),
    ]);
    return _SellerData(
      seller,
      results[0] as List,
      results[1] as List,
      (results[2] as List).length,
      results[3] as Map<String, dynamic>?,
    );
  }

  void _refresh() => setState(() => _data = _load());

  Future<void> _add(String sellerId, {required bool product}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _SellerEntryPage(
          client: widget.client,
          sellerId: sellerId,
          product: product,
        ),
      ),
    );
    if (saved == true && mounted) _refresh();
  }

  Widget _dashboard(_SellerData data) {
    final seller = data.seller;
    final status = seller['verification'] as String? ?? 'pending';
    final now = DateTime.now();
    final week = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final earnings = data.orders
        .where((o) {
          final date = DateTime.tryParse(o['created_at'] as String? ?? '');
          return o['status'] == 'delivered' &&
              date != null &&
              !date.isBefore(week);
        })
        .fold<num>(0, (sum, o) => sum + (o['seller_payout'] as num? ?? 0));
    final checks = [
      (
        'Shop details',
        (seller['business_name'] as String? ?? '').isNotEmpty &&
            (seller['city'] as String? ?? '').isNotEmpty,
      ),
      ('Phone', (data.privateDetails?['phone'] as String? ?? '').isNotEmpty),
      (
        'KYC document',
        (data.privateDetails?['kyc_doc_url'] as String? ?? '').isNotEmpty,
      ),
    ];
    final complete = checks.where((x) => x.$2).length;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                seller['business_name'] as String? ?? 'Seller dashboard',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Chip(label: Text(status[0].toUpperCase() + status.substring(1))),
          ],
        ),
        if (status == 'pending')
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Verification checklist',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: complete / checks.length),
                  const SizedBox(height: 8),
                  for (final check in checks)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        check.$2 ? Icons.check_circle : Icons.circle_outlined,
                      ),
                      title: Text(check.$1),
                    ),
                  FilledButton(
                    onPressed: () async {
                      final saved = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => _SellerApplicationPage(
                            client: widget.client,
                            seller: seller,
                            details: data.privateDetails,
                          ),
                        ),
                      );
                      if (saved == true && mounted) _refresh();
                    },
                    child: const Text('Complete seller application'),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.7,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          children: [
            _Metric('New enquiries', '${data.enquiries}'),
            _Metric(
              'Active listings',
              '${data.listings.where((x) => x['status'] == 'active').length}',
            ),
            _Metric(
              'Orders to pack',
              '${data.orders.where((x) => x['status'] == 'confirmed').length}',
            ),
            _Metric('Week earnings', '₹${earnings.toStringAsFixed(0)}'),
          ],
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: () => _add(seller['id'] as String, product: false),
          icon: const Icon(Icons.add),
          label: const Text('List a pet'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _add(seller['id'] as String, product: true),
          icon: const Icon(Icons.add),
          label: const Text('Add product'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        ['Dashboard', 'Listings', 'Orders', 'Chats', 'Profile'][_tab],
      ),
      actions: [
        IconButton(
          onPressed: widget.onNotifications,
          tooltip: 'Notifications',
          icon: const Icon(Icons.notifications_outlined),
        ),
      ],
    ),
    body: _tab == 3
        ? ConversationList(client: widget.client, seller: true)
        : _tab == 4
        ? Center(
            child: FilledButton(
              onPressed: widget.onProfile,
              child: const Text('Open profile and switch mode'),
            ),
          )
        : FutureBuilder<_SellerData>(
            future: _data,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LinearProgressIndicator();
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return Center(
                  child: TextButton(
                    onPressed: _refresh,
                    child: const Text('Could not load dashboard. Retry'),
                  ),
                );
              }
              final data = snapshot.data!;
              if (_tab == 0) {
                return RefreshIndicator(
                  onRefresh: () async {
                    _refresh();
                    await _data;
                  },
                  child: _dashboard(data),
                );
              }
              final rows = _tab == 1 ? data.listings : data.orders;
              if (rows.isEmpty) {
                return Center(
                  child: Text(
                    _tab == 1 ? 'No listings yet.' : 'No orders yet.',
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final row in rows)
                    Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            leading: _tab == 1
                                ? _listingCover(row as Map)
                                : null,
                            title: Text(
                              (_tab == 1 ? row['title'] : row['order_no'])
                                      as String? ??
                                  'Item',
                            ),
                            subtitle: Text(row['status'] as String? ?? ''),
                          ),
                          if (_tab == 1)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                              child: Wrap(
                                spacing: 8,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () => _editPhoto(
                                      Map<String, dynamic>.from(row as Map),
                                    ),
                                    icon: const Icon(Icons.image_outlined),
                                    label: const Text('Edit photos'),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (value) => setState(() => _tab = value),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          label: 'Dashboard',
        ),
        NavigationDestination(icon: Icon(Icons.pets), label: 'Listings'),
        NavigationDestination(
          icon: Icon(Icons.inventory_2_outlined),
          label: 'Orders',
        ),
        NavigationDestination(
          icon: Icon(Icons.chat_bubble_outline),
          label: 'Chats',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          label: 'Profile',
        ),
      ],
    ),
  );

  Future<void> _editPhoto(Map<String, dynamic> listing) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            _ListingPhotoPage(client: widget.client, listing: listing),
      ),
    );
    if (saved == true && mounted) _refresh();
  }

  Widget _listingCover(Map row) {
    final media =
        (row['listing_media'] as List? ?? [])
            .whereType<Map>()
            .where((m) => m['is_video'] != true && m['url'] is String)
            .toList()
          ..sort(
            (a, b) => (a['sort_order'] ?? 0).compareTo(b['sort_order'] ?? 0),
          );
    if (media.isEmpty) return const Icon(Icons.pets);
    final url = media.first['url'] as String;
    return InkWell(
      onTap: () => showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Text('Photo unavailable.'),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
      child: Image.network(
        url,
        width: 54,
        height: 54,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
      ),
    );
  }
}

class _SellerApplicationPage extends StatefulWidget {
  const _SellerApplicationPage({
    required this.client,
    required this.seller,
    required this.details,
  });
  final SupabaseClient client;
  final Map<String, dynamic> seller;
  final Map<String, dynamic>? details;

  @override
  State<_SellerApplicationPage> createState() => _SellerApplicationPageState();
}

class _SellerApplicationPageState extends State<_SellerApplicationPage> {
  final _form = GlobalKey<FormState>();
  late String _type = widget.seller['type'] as String? ?? 'individual';
  final _values = <String, String>{};
  bool _saving = false;
  _Asset? _document;

  Future<void> _pickDocument() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );
      if (file == null) return;
      final asset = await _readAsset(file);
      if (!mounted) return;
      if (asset == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document must be 8 MB or smaller.')),
        );
      } else {
        setState(() => _document = asset);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the document picker.')),
        );
      }
    }
  }

  static const _types = [
    'individual',
    'pet_shop',
    'dog_cat_breeder',
    'bird_breeder',
    'aquarium',
    'shelter',
    'grocery_store',
  ];

  @override
  void initState() {
    super.initState();
    for (final entry in widget.seller.entries) {
      if (entry.value is String) _values[entry.key] = entry.value as String;
    }
    for (final entry in (widget.details ?? {}).entries) {
      if (entry.value is String) _values[entry.key] = entry.value as String;
    }
  }

  Widget _field(
    String key,
    String label, {
    bool required = false,
    TextInputType? keyboard,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      initialValue: _values[key] ?? '',
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      onChanged: (value) => _values[key] = value.trim(),
      validator: (value) =>
          required && (value ?? '').trim().isEmpty ? 'Required' : null,
    ),
  );

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    if (_document == null && (_values['kyc_doc_url'] ?? '').isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a KYC document first.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final id = widget.seller['id'] as String;
      final documentRef = _document == null
          ? _values['kyc_doc_url']
          : 'storage://kyc-docs/${await _uploadAsset(widget.client, 'kyc-docs', _document!)}';
      await widget.client
          .from('seller_profiles')
          .update({
            'business_name': _values['business_name'],
            'type': _type,
            'city': _values['city'],
            'state': _values['state'],
            'pincode': _values['pincode'],
            'description': _values['description'],
          })
          .eq('id', id);
      await widget.client.from('seller_private').upsert({
        'seller_id': id,
        'phone': _values['phone'],
        'whatsapp': _values['whatsapp'],
        'address': _values['address'],
        'pincode': _values['pincode'],
        'gst_number': _values['gst_number'],
        'license_number': _values['license_number'],
        'kyc_doc_url': documentRef,
      }, onConflict: 'seller_id');
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save the application. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Seller application')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Shop details',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _field('business_name', 'Shop or business name', required: true),
          DropdownButtonFormField<String>(
            initialValue: _types.contains(_type) ? _type : 'individual',
            decoration: const InputDecoration(labelText: 'Seller type'),
            items: [
              for (final type in _types)
                DropdownMenuItem(
                  value: type,
                  child: Text(type.replaceAll('_', ' ')),
                ),
            ],
            onChanged: (value) => setState(() => _type = value ?? 'individual'),
          ),
          const SizedBox(height: 12),
          _field('city', 'City', required: true),
          _field('state', 'State'),
          _field('pincode', 'Pincode'),
          _field('description', 'About the shop'),
          const Text(
            'Contact and verification',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _field(
            'phone',
            'Phone number',
            required: true,
            keyboard: TextInputType.phone,
          ),
          _field('whatsapp', 'WhatsApp number', keyboard: TextInputType.phone),
          _field('address', 'Shop address', required: true),
          _field('gst_number', 'GST number (optional)'),
          _field('license_number', 'License number (if applicable)'),
          const Text(
            'KYC document',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          if (_document != null) ...[
            if (_extension(_document!.name) != 'pdf')
              SizedBox(
                height: 140,
                child: Image.memory(_document!.bytes!, fit: BoxFit.contain),
              ),
            Text(_document!.name),
          ] else if ((_values['kyc_doc_url'] ?? '').isNotEmpty)
            const Text(
              'A document is already attached. Choose a file to replace it.',
            ),
          OutlinedButton.icon(
            onPressed: _saving ? null : _pickDocument,
            icon: const Icon(Icons.upload_file),
            label: const Text('Choose JPG, PNG or PDF'),
          ),
          const Text(
            'The admin can review your submitted details in the website dashboard.',
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: const Text('Save application'),
          ),
        ],
      ),
    ),
  );
}

class _SellerData {
  const _SellerData(
    this.seller,
    this.listings,
    this.orders,
    this.enquiries,
    this.privateDetails,
  );
  final Map<String, dynamic> seller;
  final List listings;
  final List orders;
  final int enquiries;
  final Map<String, dynamic>? privateDetails;
}

class _ListingPhotoPage extends StatefulWidget {
  const _ListingPhotoPage({required this.client, required this.listing});
  final SupabaseClient client;
  final Map<String, dynamic> listing;

  @override
  State<_ListingPhotoPage> createState() => _ListingPhotoPageState();
}

class _Asset {
  const _Asset({required this.name, this.bytes, this.url, this.id});
  final String name;
  final Uint8List? bytes;
  final String? url;
  final String? id;
}

String _extension(String name) => name.split('.').last.toLowerCase();

Future<_Asset?> _readAsset(PlatformFile file) async {
  final size = file.lengthSync() ?? await file.length();
  if (size != null && size > 8 * 1024 * 1024) return null;
  final bytes = await file.readAsBytes();
  if (bytes.length > 8 * 1024 * 1024) return null;
  return _Asset(name: file.name, bytes: bytes);
}

Future<String> _uploadAsset(
  SupabaseClient client,
  String bucket,
  _Asset asset,
) async {
  final user = client.auth.currentUser;
  if (user == null || asset.bytes == null) throw StateError('File unavailable');
  final ext = _extension(asset.name);
  final contentType = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
    'pdf': 'application/pdf',
  }[ext];
  if (contentType == null) throw StateError('Unsupported file type');
  final path = '${user.id}/${DateTime.now().microsecondsSinceEpoch}.$ext';
  await client.storage
      .from(bucket)
      .uploadBinary(
        path,
        asset.bytes!,
        fileOptions: FileOptions(contentType: contentType),
      );
  return path;
}

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({
    required this.photos,
    required this.onChanged,
    this.limit = 3,
  });
  final List<_Asset> photos;
  final ValueChanged<List<_Asset>> onChanged;
  final int limit;

  Future<void> _pick(BuildContext context) async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
      );
      final next = [...photos];
      var skipped = false;
      for (final file in files) {
        if (next.length >= limit) {
          skipped = true;
          break;
        }
        final asset = await _readAsset(file);
        if (asset == null) {
          skipped = true;
          continue;
        }
        next.add(asset);
      }
      if (!context.mounted) return;
      onChanged(next);
      if (skipped) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Use up to 3 photos, maximum 8 MB each.'),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open photos. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Photos ${photos.length}/$limit',
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      const Text('The first photo is the cover. Tap a photo to preview.'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < photos.length; i++)
            SizedBox(
              width: 100,
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (ctx) => Dialog(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _image(photos[i], height: 340),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    child: _image(photos[i], height: 82),
                  ),
                  if (i == 0) const Text('Cover'),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (i > 0)
                        IconButton(
                          tooltip: 'Set as cover',
                          icon: const Icon(Icons.star_outline),
                          onPressed: () {
                            final next = [...photos];
                            final item = next.removeAt(i);
                            next.insert(0, item);
                            onChanged(next);
                          },
                        ),
                      IconButton(
                        tooltip: 'Remove photo',
                        icon: const Icon(Icons.close),
                        onPressed: () => onChanged([...photos]..removeAt(i)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
      if (photos.length < limit)
        OutlinedButton.icon(
          onPressed: () => _pick(context),
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: const Text('Choose photos'),
        ),
    ],
  );

  Widget _image(_Asset asset, {required double height}) => SizedBox(
    height: height,
    width: double.infinity,
    child: asset.bytes != null
        ? Image.memory(
            asset.bytes!,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
          )
        : Image.network(
            asset.url!,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
          ),
  );
}

class _ListingPhotoPageState extends State<_ListingPhotoPage> {
  late final List<_Asset> _photos =
      ((widget.listing['listing_media'] as List? ?? [])
              .whereType<Map>()
              .where((m) => m['is_video'] != true)
              .toList()
            ..sort(
              (a, b) => (a['sort_order'] ?? 0).compareTo(b['sort_order'] ?? 0),
            ))
          .map(
            (m) => _Asset(
              name: 'Photo',
              url: m['url'] as String,
              id: m['id'] as String,
            ),
          )
          .toList();
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final rows = <Map<String, dynamic>>[];
      for (var i = 0; i < _photos.length; i++) {
        final photo = _photos[i];
        final url =
            photo.url ??
            widget.client.storage
                .from('listing-media')
                .getPublicUrl(
                  await _uploadAsset(widget.client, 'listing-media', photo),
                );
        rows.add({
          'listing_id': widget.listing['id'],
          'url': url,
          'is_video': false,
          'sort_order': i,
        });
      }
      final original = (widget.listing['listing_media'] as List? ?? [])
          .whereType<Map>()
          .where((m) => m['is_video'] != true);
      final kept = _photos.map((p) => p.id).whereType<String>().toSet();
      for (final old in original) {
        if (!kept.contains(old['id'])) {
          await widget.client
              .from('listing_media')
              .delete()
              .eq('id', old['id']);
        }
      }
      for (var i = 0; i < _photos.length; i++) {
        final id = _photos[i].id;
        if (id != null) {
          await widget.client
              .from('listing_media')
              .update({'sort_order': i})
              .eq('id', id);
        } else {
          await widget.client.from('listing_media').insert(rows[i]);
        }
      }
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not save photos. Refresh the listing and try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit listing photos')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          widget.listing['title'] as String? ?? 'Listing',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        _PhotoPicker(
          photos: _photos,
          onChanged: (next) => setState(() {
            _photos
              ..clear()
              ..addAll(next);
          }),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving…' : 'Save photos'),
        ),
      ],
    ),
  );
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
          ),
          Text(label, overflow: TextOverflow.ellipsis),
        ],
      ),
    ),
  );
}

class _SellerEntryPage extends StatefulWidget {
  const _SellerEntryPage({
    required this.client,
    required this.sellerId,
    required this.product,
  });
  final SupabaseClient client;
  final String sellerId;
  final bool product;

  @override
  State<_SellerEntryPage> createState() => _SellerEntryPageState();
}

class _SellerEntryPageState extends State<_SellerEntryPage> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _city = TextEditingController();
  late final Future<List<Map<String, dynamic>>> _categories = widget.client
      .from(widget.product ? 'product_categories' : 'pet_categories')
      .select('id,name')
      .order('name');
  int? _category;
  String _purpose = 'sale';
  bool _saving = false;
  List<_Asset> _photos = [];

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _city.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final price = num.tryParse(_price.text.trim());
    if (_name.text.trim().isEmpty ||
        price == null ||
        price < 0 ||
        (!widget.product && _category == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a name, price and pet category.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final bucket = widget.product ? 'product-images' : 'listing-media';
      final urls = <String>[];
      for (final photo in _photos) {
        final path = await _uploadAsset(widget.client, bucket, photo);
        urls.add(widget.client.storage.from(bucket).getPublicUrl(path));
      }
      if (widget.product) {
        await widget.client.from('products').insert({
          'seller_id': widget.sellerId,
          'name': _name.text.trim(),
          'price': price,
          'category_id': _category,
          if (urls.isNotEmpty) 'image_urls': urls,
        });
      } else {
        final listing = await widget.client
            .from('pet_listings')
            .insert({
              'seller_id': widget.sellerId,
              'title': _name.text.trim(),
              'category_id': _category,
              'purpose': _purpose,
              'city': _city.text.trim(),
              if (_purpose == 'sale') 'price': price,
              if (_purpose == 'adoption') 'adoption_fee': price,
              if (_purpose == 'mating') 'stud_fee': price,
              'status': 'pending_review',
            })
            .select('id')
            .single();
        if (urls.isNotEmpty) {
          await widget.client.from('listing_media').insert([
            for (var i = 0; i < urls.length; i++)
              {
                'listing_id': listing['id'],
                'url': urls[i],
                'is_video': false,
                'sort_order': i,
              },
          ]);
        }
      }
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not save. Check your connection and try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.product ? 'Add product' : 'List a pet')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          controller: _name,
          decoration: InputDecoration(
            labelText: widget.product ? 'Product name' : 'Listing title',
          ),
        ),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _categories,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Could not load categories.');
            }
            if (!snapshot.hasData) return const LinearProgressIndicator();
            return DropdownButtonFormField<int>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                for (final row in snapshot.data!)
                  DropdownMenuItem(
                    value: row['id'] as int,
                    child: Text(row['name'] as String),
                  ),
              ],
              onChanged: (value) => setState(() => _category = value),
            );
          },
        ),
        if (!widget.product) ...[
          DropdownButtonFormField<String>(
            initialValue: _purpose,
            decoration: const InputDecoration(labelText: 'Purpose'),
            items: const [
              DropdownMenuItem(value: 'sale', child: Text('Sale')),
              DropdownMenuItem(value: 'adoption', child: Text('Adoption')),
              DropdownMenuItem(value: 'mating', child: Text('Mating')),
            ],
            onChanged: (value) => setState(() => _purpose = value ?? 'sale'),
          ),
          TextField(
            controller: _city,
            decoration: const InputDecoration(labelText: 'City'),
          ),
        ],
        TextField(
          controller: _price,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Price or fee (₹)'),
        ),
        const SizedBox(height: 16),
        _PhotoPicker(
          photos: _photos,
          limit: widget.product ? 1 : 3,
          onChanged: (next) => setState(() => _photos = next),
        ),
        if (!widget.product)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text('New pet listings enter the pending review queue.'),
          ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(widget.product ? 'Save product' : 'Submit for review'),
        ),
      ],
    ),
  );
}

class ConversationList extends StatefulWidget {
  const ConversationList({
    super.key,
    required this.client,
    required this.seller,
    this.onBrowse,
  });
  final SupabaseClient client;
  final bool seller;
  final VoidCallback? onBrowse;

  @override
  State<ConversationList> createState() => _ConversationListState();
}

class _ConversationListState extends State<ConversationList> {
  final _search = TextEditingController();
  String _query = '';
  late Future<List<Map<String, dynamic>>> _conversations = _load();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final user = widget.client.auth.currentUser;
    if (user == null) return [];
    String column = 'buyer_id';
    String id = user.id;
    if (widget.seller) {
      final seller = await widget.client
          .from('seller_profiles')
          .select('id')
          .eq('owner_id', user.id)
          .maybeSingle();
      if (seller == null) return [];
      column = 'seller_id';
      id = seller['id'] as String;
    }
    return await widget.client
        .from('conversations')
        .select(
          'id,listing_id,last_message_at,pet_listings(title,image_urls),seller_profiles(business_name,verification),messages(body,created_at)',
        )
        .eq(column, id)
        .order('last_message_at', ascending: false)
        .order('created_at', ascending: false, referencedTable: 'messages')
        .limit(1, referencedTable: 'messages');
  }

  Widget _conversationAvatar(Map<String, dynamic> row, String name) {
    final urls = row['pet_listings']?['image_urls'] as List? ?? [];
    final url = urls.whereType<String>().where((v) => v.isNotEmpty).firstOrNull;
    return CircleAvatar(
      radius: 27,
      backgroundImage: url == null ? null : NetworkImage(url),
      child: url == null
          ? Text(name.isEmpty ? '?' : name[0].toUpperCase())
          : null,
    );
  }

  String _date(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (date == null) return '';
    final now = DateTime.now();
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }
    return '${date.day}/${date.month}';
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Messages',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text('Direct conversations with verified sellers'),
            const SizedBox(height: 16),
            TextField(
              controller: _search,
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Search sellers or pets',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(28)),
                ),
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ],
        ),
      ),
      Expanded(
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _conversations,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: TextButton(
                  onPressed: () => setState(() => _conversations = _load()),
                  child: const Text('Could not load chats. Retry'),
                ),
              );
            }
            final rows = (snapshot.data ?? []).where((row) {
              final name =
                  row['seller_profiles']?['business_name']?.toString() ?? '';
              final title = row['pet_listings']?['title']?.toString() ?? '';
              final messages = row['messages'] as List? ?? [];
              final body = messages.isEmpty
                  ? ''
                  : messages.first['body']?.toString() ?? '';
              return '$name $title $body'.toLowerCase().contains(_query);
            }).toList();
            if (rows.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.forum_outlined, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        _query.isEmpty
                            ? 'No chats yet'
                            : 'No matching conversations',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      if (_query.isEmpty && widget.onBrowse != null)
                        FilledButton(
                          onPressed: widget.onBrowse,
                          child: const Text('Browse pets'),
                        ),
                    ],
                  ),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: rows.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final row = rows[index];
                final seller = row['seller_profiles'] as Map?;
                final title =
                    row['pet_listings']?['title']?.toString() ?? 'Conversation';
                final name = widget.seller
                    ? title
                    : seller?['business_name']?.toString() ?? title;
                final messages = row['messages'] as List? ?? [];
                final body = messages.isEmpty
                    ? title
                    : messages.first['body']?.toString() ?? title;
                return Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: _conversationAvatar(row, name),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (!widget.seller &&
                            seller?['verification'] == 'verified')
                          const Padding(
                            padding: EdgeInsets.only(right: 6),
                            child: Icon(Icons.verified, size: 16),
                          ),
                        Text(
                          _date(row['last_message_at']),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    subtitle: Text(
                      body,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ConversationPage(
                            client: widget.client,
                            id: row['id'] as String,
                          ),
                        ),
                      );
                      if (mounted) setState(() => _conversations = _load());
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    ],
  );
}

class ConversationPage extends StatefulWidget {
  const ConversationPage({super.key, required this.client, required this.id});
  final SupabaseClient client;
  final String id;

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  final _input = TextEditingController();
  late final Stream<List<Map<String, dynamic>>> _messages = widget.client
      .from('messages')
      .stream(primaryKey: ['id'])
      .eq('conversation_id', widget.id)
      .order('created_at');
  bool _sending = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final user = widget.client.auth.currentUser;
    final text = _input.text.trim();
    if (user == null || text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await widget.client.from('messages').insert({
        'conversation_id': widget.id,
        'sender_id': user.id,
        'body': text,
      });
      _input.clear();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not send message.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Chat')),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _messages,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Could not load messages.'));
                }
                if (!snapshot.hasData) return const LinearProgressIndicator();
                final messages = snapshot.data!;
                if (messages.isEmpty) {
                  return const Center(child: Text('Start the conversation.'));
                }
                return ListView(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  children: [
                    for (final message in messages.reversed)
                      Align(
                        alignment:
                            message['sender_id'] ==
                                widget.client.auth.currentUser?.id
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(message['body'] as String? ?? ''),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    decoration: const InputDecoration(hintText: 'Message'),
                  ),
                ),
                IconButton(
                  onPressed: _sending ? null : _send,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
