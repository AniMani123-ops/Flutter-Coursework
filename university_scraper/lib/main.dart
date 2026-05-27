import 'dart:async';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:webview_windows/webview_windows.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as htmlParser;
import 'package:html/dom.dart' as dom;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'APU People Scraper',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const HomePage(),
    );
  }
}

// ─── Data Model ───────────────────────────────────────────────────────────────

class Member {
  final String name;
  final String location;
  final String interests;
  final String? photoUrl;

  Member({
    required this.name,
    required this.location,
    required this.interests,
    this.photoUrl,
  });
}

// ─── WebView HTML Fetcher ─────────────────────────────────────────────────────


class WebFetcher {
  static const _base = 'https://azimpremjiuniversity.edu.in';
  final void Function(String)? onStatus;

  WebFetcher({this.onStatus});

  /// Load [url] in a temporary WebviewController and return the rendered HTML.
  Future<String> fetchHtml(String url) async {
    final controller = WebviewController();
    await controller.initialize();
    await controller.loadUrl(url);
    // Wait for the page (and JS) to finish rendering
    await Future.delayed(const Duration(seconds: 2));
    final result = await controller.executeScript(
      'document.documentElement.outerHTML',
    );
    await controller.dispose();
    return result?.toString() ?? '';
  }

  /// Scrape all pages and return all Members.
  Future<List<Member>> scrapeAll() async {
    final members = <Member>[];

    onStatus?.call('Loading page 1…');
    final html1 = await fetchHtml('$_base/people');
    final doc1 = htmlParser.parse(html1);
    members.addAll(_parseMembers(doc1));

    final pageUrls = _getPaginationUrls(doc1);
    onStatus?.call('Found ${pageUrls.length + 1} page(s) total');

    for (int i = 0; i < pageUrls.length; i++) {
      onStatus?.call('Loading page ${i + 2} of ${pageUrls.length + 1}…');
      final html = await fetchHtml(pageUrls[i]);
      final doc = htmlParser.parse(html);
      members.addAll(_parseMembers(doc));
    }

    return members;
  }

  List<String> _getPaginationUrls(dom.Document doc) {
    final urls = <String>{};
    for (final a in doc.querySelectorAll(
        'a[href*="page="], .pager a, li.pager__item a')) {
      final href = a.attributes['href'] ?? '';
      if (href.contains('page=') || href.contains('/people?')) {
        urls.add(href.startsWith('http') ? href : '$_base$href');
      }
    }
    return urls.toList();
  }

  List<Member> _parseMembers(dom.Document doc) {
    var cards = doc.querySelectorAll(
      '.views-row, '
      'article[class*="person"], article[class*="people"], '
      '.people-card, .staff-card, .card--person, '
      '.view-people .views-row, '
      '.view-content > div[class*="views-row"]',
    );

    if (cards.isEmpty) {
      cards = doc.querySelectorAll(
          '.view-content > div, .view-content > article');
    }

    return cards.map(_parseCard).whereType<Member>().toList();
  }

  Member? _parseCard(dom.Element card) {
    final nameEl = card.querySelector(
      'h2, h3, h4, '
      '.field--name-title, .views-field-title, '
      '[class*="name"] a, [class*="name"]',
    );
    final name = nameEl?.text.trim() ?? '';
    if (name.isEmpty) return null;

    final locEl = card.querySelector(
      '[class*="location"], [class*="city"], [class*="campus"], '
      '.field--name-field-location, .views-field-field-location',
    );
    final location = locEl?.text.trim() ?? 'Not specified';

    final intEl = card.querySelector(
      '[class*="interest"], [class*="research"], [class*="designation"], '
      '[class*="specializ"], [class*="expertise"], '
      '.field--name-field-interests, .views-field-field-interests, '
      '.field--name-body, [class*="description"]',
    );
    final interests = intEl?.text.trim() ?? 'Not specified';

    String? photoUrl;
    final img = card.querySelector('img');
    if (img != null) {
      final src = img.attributes['src'] ?? img.attributes['data-src'] ?? '';
      if (src.isNotEmpty) {
        photoUrl = src.startsWith('http') ? src : '$_base$src';
      }
    }

    return Member(
        name: name, location: location, interests: interests, photoUrl: photoUrl);
  }

  static Future<Uint8List?> downloadImage(String url) async {
    try {
      final resp =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 200) return resp.bodyBytes;
    } catch (_) {}
    return null;
  }
}

// ─── PDF Builder ──────────────────────────────────────────────────────────────

class PdfBuilder {
  static Future<File> build(
    List<Member> members, {
    bool includePhotos = true,
    void Function(String)? onStatus,
  }) async {
    final pdf = pw.Document();

    // Title page
    pdf.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (ctx) => pw.Center(
        child: pw.Column(
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: [
            pw.Text('Azim Premji University',
                style: pw.TextStyle(
                    fontSize: 26, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 12),
            pw.Text('People Directory',
                style: const pw.TextStyle(fontSize: 18)),
            pw.SizedBox(height: 8),
            pw.Text('Total members: ${members.length}',
                style: const pw.TextStyle(
                    fontSize: 14, color: PdfColors.grey700)),
          ],
        ),
      ),
    ));

    // 3 members per page
    const perPage = 3;
    for (int i = 0; i < members.length; i += perPage) {
      final chunk =
          members.sublist(i, (i + perPage).clamp(0, members.length));
      onStatus?.call('Building PDF… ${i + chunk.length}/${members.length}');

      final widgets = <pw.Widget>[];
      for (final m in chunk) {
        pw.ImageProvider? img;
        if (includePhotos && m.photoUrl != null) {
          final bytes = await WebFetcher.downloadImage(m.photoUrl!);
          if (bytes != null) {
            try {
              img = pw.MemoryImage(bytes);
            } catch (_) {}
          }
        }
        widgets.add(_card(m, img));
        widgets.add(pw.Divider(color: PdfColors.grey300));
        widgets.add(pw.SizedBox(height: 6));
      }

      pdf.addPage(pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: widgets,
        ),
      ));
    }

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/apu_people.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  static pw.Widget _card(Member m, pw.ImageProvider? photo) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (photo != null) ...[
          pw.ClipRRect(
            horizontalRadius: 4,
            verticalRadius: 4,
            child: pw.Image(photo,
                width: 70, height: 70, fit: pw.BoxFit.cover),
          ),
          pw.SizedBox(width: 12),
        ],
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(m.name,
                  style: pw.TextStyle(
                      fontSize: 13, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 3),
              _row('Location', m.location),
              _row('Interests', m.interests),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _row(String label, String value) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 2),
        child: pw.RichText(
          text: pw.TextSpan(children: [
            pw.TextSpan(
                text: '$label: ',
                style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.grey800)),
            pw.TextSpan(
                text: value,
                style: const pw.TextStyle(
                    fontSize: 10, color: PdfColors.grey700)),
          ]),
        ),
      );
}

// ─── UI ───────────────────────────────────────────────────────────────────────

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _status = 'Ready. Tap the button to start.';
  bool _running = false;
  bool _includePhotos = true;
  File? _pdfFile;
  int _memberCount = 0;

  late final WebFetcher _fetcher;

  @override
  void initState() {
    super.initState();
    _fetcher = WebFetcher(onStatus: (s) => setState(() => _status = s));
  }

  Future<void> _run() async {
    setState(() {
      _running = true;
      _status = 'Starting…';
      _pdfFile = null;
      _memberCount = 0;
    });

    try {
      final members = await _fetcher.scrapeAll();
      setState(() => _memberCount = members.length);

      if (members.isEmpty) {
        setState(() {
          _status =
              '⚠️ No members found.\nTip: inspect the HTML to update the CSS selectors.';
          _running = false;
        });
        return;
      }

      setState(
          () => _status = 'Scraped ${members.length} members. Building PDF…');
      final file = await PdfBuilder.build(
        members,
        includePhotos: _includePhotos,
        onStatus: (s) => setState(() => _status = s),
      );

      setState(() {
        _pdfFile = file;
        _status = '✅ Done!\n${file.path}';
        _running = false;
      });
    } catch (e) {
      setState(() {
        _status = '❌ Error: $e';
        _running = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('APU People → PDF'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('What this does:',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    const Text(
                      '1. Uses Edge WebView2 (Windows) — no 403 errors\n'
                      '2. Extracts name, location, interests & photo\n'
                      '3. Generates a formatted PDF',
                    ),
                    const SizedBox(height: 12),
                    Row(children: [
                      Switch(
                        value: _includePhotos,
                        onChanged: _running
                            ? null
                            : (v) => setState(() => _includePhotos = v),
                      ),
                      const SizedBox(width: 8),
                      const Text('Include photos (Extra credit)'),
                    ]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(_status,
                  style: const TextStyle(
                      fontFamily: 'monospace', fontSize: 13)),
            ),

            if (_memberCount > 0) ...[
              const SizedBox(height: 6),
              Text('$_memberCount members scraped',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.green[700])),
            ],

            const Spacer(),

            FilledButton.icon(
              onPressed: _running ? null : _run,
              icon: _running
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.download),
              label: Text(_running ? 'Working…' : 'Scrape & Generate PDF'),
            ),
            const SizedBox(height: 12),
            if (_pdfFile != null)
              OutlinedButton.icon(
                onPressed: () => OpenFilex.open(_pdfFile!.path),
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('Open PDF'),
              ),
          ],
        ),
      ),
    );
  }
}
