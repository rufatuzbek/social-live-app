import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String kSupabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: '',
);
const String kSupabaseAnonKey = String.fromEnvironment(
  'SUPABASE_ANON_KEY',
  defaultValue: '',
);

bool get kSupabaseConfigured =>
    kSupabaseUrl.isNotEmpty && kSupabaseAnonKey.isNotEmpty;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kSupabaseConfigured) {
    await Supabase.initialize(url: kSupabaseUrl, anonKey: kSupabaseAnonKey);
  }
  runApp(const SocialLiveApp());
}

class ProfileItem {
  final String id;
  final String name;
  final int age;
  final String city;
  final String bio;
  final bool isLive;
  bool liked;
  bool greeted;

  ProfileItem({
    required this.id,
    required this.name,
    required this.age,
    required this.city,
    required this.bio,
    this.isLive = false,
    this.liked = false,
    this.greeted = false,
  });
}

class MomentPost {
  final String id;
  final String author;
  final String caption;
  final String tag;
  int likes;
  bool likedByMe;
  final List<String> comments;

  MomentPost({
    required this.id,
    required this.author,
    required this.caption,
    required this.tag,
    this.likes = 0,
    this.likedByMe = false,
    List<String>? comments,
  }) : comments = comments ?? [];
}

class ChatThread {
  final String id;
  final String name;
  final String lastMessage;
  final int visits;
  final List<String> messages;

  ChatThread({
    required this.id,
    required this.name,
    required this.lastMessage,
    required this.visits,
    List<String>? messages,
  }) : messages = messages ?? [lastMessage];
}

class SocialLiveApp extends StatelessWidget {
  const SocialLiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Social Live',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF4F8B)),
        useMaterial3: true,
      ),
      home: const HomeShell(),
    );
  }
}
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  String _userName = 'Ruslan';
  String _userCity = 'Nukus';
  int _coins = 250;
  int _diamonds = 40;
  bool _isSvip = false;

  final List<ProfileItem> _profiles = [
    ProfileItem(
      id: 'p1',
      name: 'Madina',
      age: 22,
      city: 'Toshkent',
      bio: 'Sayohat, musiqa va kechki efirlar.',
      isLive: true,
    ),
    ProfileItem(
      id: 'p2',
      name: 'Aziza',
      age: 24,
      city: 'Samarqand',
      bio: 'Fotografiya va qahva ishqibozi.',
    ),
    ProfileItem(
      id: 'p3',
      name: 'Dilnoza',
      age: 21,
      city: 'Nukus',
      bio: 'Yangi tanishuvlar va suhbat.',
      isLive: true,
    ),
  ];

  final List<MomentPost> _moments = [
    MomentPost(
      id: 'm1',
      author: 'Madina',
      caption: 'Bugungi kechki sayrdan lahzalar.',
      tag: 'Kundalik',
      likes: 12,
      comments: ['Zo‘r chiqibdi!', 'Efirga qachon chiqasiz?'],
    ),
    MomentPost(
      id: 'm2',
      author: 'Aziza',
      caption: 'Yangi kamera bilan ilk kadr.',
      tag: 'Foto',
      likes: 8,
    ),
  ];

  final List<ChatThread> _chats = [
    ChatThread(
      id: 'c1',
      name: 'Madina',
      lastMessage: 'Salom! Efirga kirasanmi?',
      visits: 5,
    ),
    ChatThread(
      id: 'c2',
      name: 'Aziza',
      lastMessage: 'Profilingizga tashrif buyurdim.',
      visits: 2,
    ),
  ];

  final List<String> _liveMessages = [
    'Xush kelibsiz! Jonli suhbat boshlandi.',
  ];
  bool _hostingLive = false;
  int _liveViewers = 18;

  void _sendGift(String targetName, int coinCost, int diamondGain, String gift) {
    if (_coins < coinCost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tangalar yetarli emas. Men bo‘limidan to‘ldiring.')),
      );
      return;
    }
    setState(() {
      _coins -= coinCost;
      _diamonds += diamondGain;
      _liveMessages.add('$_userName -> $targetName: $gift sovg‘a yubordi!');
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$targetName ga $gift yuborildi (-$coinCost tanga)')),
    );
  }

  Widget _buildDiscoverTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _profiles.length,
      itemBuilder: (context, i) {
        final p = _profiles[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      child: Text(p.name.substring(0, 1)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${p.name}, ${p.age}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text('${p.city} · ${p.bio}'),
                        ],
                      ),
                    ),
                    if (p.isLive)
                      const Chip(
                        label: Text('LIVE'),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    IconButton.filledTonal(
                      onPressed: () => setState(() {
                        p.liked = !p.liked;
                      }),
                      icon: Icon(p.liked ? Icons.favorite : Icons.favorite_border),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          p.greeted = true;
                          final existing = _chats.where((c) => c.name == p.name);
                          if (existing.isEmpty) {
                            _chats.insert(
                              0,
                              ChatThread(
                                id: 'c_${p.id}',
                                name: p.name,
                                lastMessage: 'Hi! Tanishganimdan xursandman.',
                                visits: 1,
                              ),
                            );
                          } else {
                            existing.first.messages.add('$_userName: Hi!');
                          }
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${p.name} ga Hi yuborildi')),
                        );
                      },
                      child: Text(p.greeted ? 'Yuborildi' : 'Hi'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openNewMomentDialog() {
    final captionCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Yangi lahza'),
        content: TextField(
          controller: captionCtrl,
          decoration: const InputDecoration(hintText: 'Post matnini kiriting...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Bekor'),
          ),
          FilledButton(
            onPressed: () {
              final text = captionCtrl.text.trim();
              if (text.isNotEmpty) {
                setState(() {
                  _moments.insert(
                    0,
                    MomentPost(
                      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
                      author: _userName,
                      caption: text,
                      tag: 'Yangi',
                    ),
                  );
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text('Joylashtirish'),
          ),
        ],
      ),
    );
  }

  void _openCommentsSheet(MomentPost post) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${post.author} — Izohlar',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...post.comments.map((c) => ListTile(dense: true, title: Text(c))),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      decoration: const InputDecoration(hintText: 'Izoh yozing...'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () {
                      final t = ctrl.text.trim();
                      if (t.isEmpty) return;
                      setState(() => post.comments.add('$_userName: $t'));
                      setSheetState(() {});
                      ctrl.clear();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMomentsTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _moments.length,
      itemBuilder: (context, i) {
        final m = _moments[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(m.author, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Chip(label: Text(m.tag), visualDensity: VisualDensity.compact),
                  ],
                ),
                const SizedBox(height: 8),
                Text(m.caption),
                const SizedBox(height: 10),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => setState(() {
                        m.likedByMe = !m.likedByMe;
                        m.likes += m.likedByMe ? 1 : -1;
                      }),
                      icon: Icon(m.likedByMe ? Icons.thumb_up : Icons.thumb_up_outlined),
                      label: Text('${m.likes}'),
                    ),
                    TextButton.icon(
                      onPressed: () => _openCommentsSheet(m),
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: Text('${m.comments.length}'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
    void _openChatSheet(ChatThread thread) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${thread.name} (${thread.visits} tashrif)',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...thread.messages.map((m) => ListTile(dense: true, title: Text(m))),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      decoration: const InputDecoration(hintText: 'Xabar yozing...'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () {
                      final t = ctrl.text.trim();
                      if (t.isEmpty) return;
                      setState(() => thread.messages.add('$_userName: $t'));
                      setSheetState(() {});
                      ctrl.clear();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLiveTab() {
    final chatCtrl = TextEditingController();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _hostingLive ? 'Siz efirdasiz' : 'Jonli efir studiyasi',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Chip(label: Text('$_liveViewers tomoshabin')),
                  ],
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () => setState(() {
                    _hostingLive = !_hostingLive;
                    _liveViewers += _hostingLive ? 7 : -7;
                    if (_liveViewers < 0) _liveViewers = 0;
                    _liveMessages.add(
                      _hostingLive
                          ? '$_userName jonli efirni boshladi!'
                          : '$_userName efirni yakunladi.',
                    );
                  }),
                  icon: Icon(_hostingLive ? Icons.stop : Icons.videocam),
                  label: Text(_hostingLive ? 'Efirni yakunlash' : 'Efirga chiqish'),
                ),
              ],
            ),
          ),
        ),
                const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            ActionChip(
              label: const Text('Atirgul (20)'),
              onPressed: () => _sendGift('Madina', 20, 10, 'Atirgul'),
            ),
            ActionChip(
              label: const Text('Toj (100)'),
              onPressed: () => _sendGift('Madina', 100, 55, 'Toj'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._liveMessages.map((msg) => ListTile(dense: true, title: Text(msg))),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: chatCtrl,
                decoration: const InputDecoration(hintText: 'Efir chatiga yozing...'),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.send),
              onPressed: () {
                final t = chatCtrl.text.trim();
                if (t.isEmpty) return;
                setState(() => _liveMessages.add('$_userName: $t'));
                chatCtrl.clear();
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChatsTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _chats.length,
      itemBuilder: (context, i) {
        final c = _chats[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(child: Text(c.name.substring(0, 1))),
            title: Text(c.name),
            subtitle: Text(c.messages.last),
            trailing: Text('${c.visits} tashrif'),
            onTap: () => _openChatSheet(c),
          ),
        );
      },
    );
  }
    void _openEditProfileDialog() {
    final nameCtrl = TextEditingController(text: _userName);
    final cityCtrl = TextEditingController(text: _userCity);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Profilni tahrirlash'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Ism'),
            ),
            TextField(
              controller: cityCtrl,
              decoration: const InputDecoration(labelText: 'Shahar'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Bekor'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                if (nameCtrl.text.trim().isNotEmpty) {
                  _userName = nameCtrl.text.trim();
                }
                if (cityCtrl.text.trim().isNotEmpty) {
                  _userCity = cityCtrl.text.trim();
                }
              });
              Navigator.pop(ctx);
            },
            child: const Text('Saqlash'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: CircleAvatar(child: Text(_userName.substring(0, 1))),
            title: Text('$_userName · $_userCity'),
            subtitle: Text(
              kSupabaseConfigured
                  ? 'Supabase ulangan'
                  : 'Mahalliy rejim (Supabase sozlanmagan)',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _openEditProfileDialog,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      const Text('Tangalar'),
                      Text(
                        '$_coins',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      const Text('Olmoslar'),
                      Text(
                        '$_diamonds',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton.tonal(
          onPressed: () => setState(() => _coins += 200),
          child: const Text('+200 tanga (test to‘ldirish)'),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          title: const Text('SVIP status'),
          subtitle: const Text('Maxsus belgi va ustunliklar'),
          value: _isSvip,
          onChanged: (v) => setState(() => _isSvip = v),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Bosh', 'Lahza', 'Jonli', 'Chat', 'Men'];
    final pages = [
      _buildDiscoverTab(),
      _buildMomentsTab(),
      _buildLiveTab(),
      _buildChatsTab(),
      _buildProfileTab(),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(titles[_index])),
      body: pages[_index],
      floatingActionButton: _index == 1
          ? FloatingActionButton(
              onPressed: _openNewMomentDialog,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Bosh'),
          NavigationDestination(icon: Icon(Icons.photo_library), label: 'Lahza'),
          NavigationDestination(icon: Icon(Icons.videocam), label: 'Jonli'),
          NavigationDestination(icon: Icon(Icons.chat_bubble), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Men'),
        ],
      ),
    );
  }
}
