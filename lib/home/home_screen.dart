import 'package:flutter/material.dart';
import 'package:routify/home/widgets/maps.dart';

class DriverHomePage extends StatefulWidget {
  const DriverHomePage({super.key});

  @override
  State<DriverHomePage> createState() => _DriverHomePageState();

  static Widget _topButton(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(18),
      ),

      child: Icon(icon, color: Colors.black),
    );
  }

  static Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(icon),

          const SizedBox(height: 12),

          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),

          const SizedBox(height: 4),

          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ],
      ),
    );
  }

  static Widget _deliveryTile({
    required String title,
    required String distance,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),

        borderRadius: BorderRadius.circular(18),
      ),

      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),

            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(14),
            ),

            child: const Icon(Icons.local_shipping_outlined),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 4),

                Text(distance, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),

          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class _DriverHomePageState extends State<DriverHomePage> {
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  bool _isExpanded = false;

  void _expandSheet() {
    setState(() {
      _isExpanded = true;
    });

    _sheetController.animateTo(
      0.65,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  void _collapseSheet() {
    setState(() {
      _isExpanded = false;
    });

    _sheetController.animateTo(
      0.15,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,

      body: Stack(
        children: [
          /// MAPA
          Positioned.fill(child: const MapSample()),

          /// OVERLAY ESCURO
          IgnorePointer(
            child: Container(color: Colors.black.withOpacity(0.10)),
          ),

          /// FECHAR SHEET AO CLICAR FORA
          if (_isExpanded)
            Positioned.fill(
              child: GestureDetector(
                onTap: _collapseSheet,
                child: Container(color: Colors.transparent),
              ),
            ),

          /// TOPO
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  DriverHomePage._topButton(Icons.notifications_outlined),

                  const SizedBox(width: 10),

                  DriverHomePage._topButton(Icons.menu),
                ],
              ),
            ),
          ),

          /// SHEET
          DraggableScrollableSheet(
            controller: _sheetController,
            initialChildSize: 0.30,
            minChildSize: 0.15,
            maxChildSize: 0.65,

            builder: (context, scrollController) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,

                onTap: () {
                  if (!_isExpanded) {
                    _expandSheet();
                  }
                },

                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),

                  child: SingleChildScrollView(
                    controller: scrollController,

                    physics: const BouncingScrollPhysics(),

                    padding: const EdgeInsets.all(20),

                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // HANDLE
                        Container(
                          width: 50,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // HEADER
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                Icons.storefront_outlined,
                                color: Colors.white,
                              ),
                            ),

                            const SizedBox(width: 14),

                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  Text(
                                    'Próxima entrega',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 14,
                                    ),
                                  ),

                                  SizedBox(height: 4),

                                  Text(
                                    'Mercado XPTO',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 24,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

                        // INFO CARDS
                        Row(
                          children: [
                            Expanded(
                              child: DriverHomePage._infoCard(
                                icon: Icons.location_on_outlined,
                                title: 'Distância',
                                value: '2.4 km',
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: DriverHomePage._infoCard(
                                icon: Icons.access_time,
                                title: 'Tempo',
                                value: '8 min',
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // ENDEREÇO
                        Container(
                          padding: const EdgeInsets.all(16),

                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(18),
                          ),

                          child: const Row(
                            children: [
                              Icon(Icons.pin_drop_outlined),

                              SizedBox(width: 12),

                              Expanded(
                                child: Text(
                                  'Rua das Flores, 120 - São Paulo',
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // OBSERVAÇÃO
                        Container(
                          width: double.infinity,

                          padding: const EdgeInsets.all(16),

                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(18),
                          ),

                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text(
                                'Observações',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),

                              SizedBox(height: 8),

                              Text('Entregar na doca lateral.'),
                            ],
                          ),
                        ),

                        const SizedBox(height: 26),

                        // BOTÕES
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 58,

                                child: ElevatedButton.icon(
                                  onPressed: () {},

                                  icon: const Icon(Icons.navigation_outlined),

                                  label: const Text(
                                    'ROTA',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black,
                                    foregroundColor: Colors.white,

                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: SizedBox(
                                height: 58,

                                child: ElevatedButton.icon(
                                  onPressed: () {},

                                  icon: const Icon(Icons.check_circle_outline),

                                  label: const Text(
                                    'ENTREGUE',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,

                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 26),

                        // PRÓXIMAS ENTREGAS
                        const Align(
                          alignment: Alignment.centerLeft,

                          child: Text(
                            'Próximas entregas',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        DriverHomePage._deliveryTile(
                          title: 'Farmácia Central',
                          distance: '3.1 km',
                        ),

                        const SizedBox(height: 12),

                        DriverHomePage._deliveryTile(
                          title: 'Loja ABC',
                          distance: '4.8 km',
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
