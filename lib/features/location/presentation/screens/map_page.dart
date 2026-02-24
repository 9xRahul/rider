import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../providers/map_provider.dart';

class MapPage extends StatelessWidget {
  MapPage({super.key});

  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MapProvider>();

    return Scaffold(
      body: Stack(
        children: [
          /// googlemap
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(20.5937, 78.9629), //show india as deafulat locaion
              zoom: 5,
            ),
            onMapCreated: (controller) {
              context.read<MapProvider>().setMapController(controller);
            },
            polylines: provider.polylines,
            markers: provider.markers,
            zoomControlsEnabled: false,
            myLocationButtonEnabled: false,
          ),

          /// Serch bar
          Positioned(
            top: 50,
            left: 16,
            right: 16,
            child: Column(
              children: [
                //search
                Material(
                  elevation: 5,
                  borderRadius: BorderRadius.circular(10),
                  child: TextField(
                    controller: _controller,
                    onChanged: (value) {
                      context.read<MapProvider>().getSuggestions(value);
                    },
                    decoration: const InputDecoration(
                      hintText: "Search destination",
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(14),
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),

                ///suggestion
                if (provider.suggestions.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(maxHeight: 250),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: provider.suggestions.length,
                      itemBuilder: (context, index) {
                        final suggestion = provider.suggestions[index];

                        return ListTile(
                          title: Text(suggestion),
                          onTap: () async {
                            _controller.text = suggestion;
                            context.read<MapProvider>().clearSuggestions();

                            await context.read<MapProvider>().searchAndRoute(
                              suggestion,
                            );
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
