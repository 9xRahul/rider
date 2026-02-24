import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rider/features/location/data/data_source/remote_data_source.dart';
import 'package:rider/features/location/data/data_source/search_remote_datasource.dart';
import 'package:rider/features/location/data/repositories/map_repo_impl.dart';
import 'package:rider/features/location/data/repositories/search_repo_impl.dart';
import 'package:rider/features/location/domain/usecases/get_route_usecase.dart';
import 'package:rider/features/location/domain/usecases/search_place_usecase.dart';
import 'package:rider/features/location/presentation/providers/map_provider.dart';
import 'package:rider/features/location/presentation/screens/map_page.dart';

import 'core/services/location_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    /// CORE
    final locationService = LocationService();

    /// DATASOURCES
    final mapRemoteDataSource = MapRemoteDataSource();
    final searchRemoteDataSource = SearchRemoteDataSource();

    /// REPOSITORIES
    final mapRepository = MapRepositoryImpl(mapRemoteDataSource);
    final searchRepository = SearchRepositoryImpl(searchRemoteDataSource);

    /// USECASES
    final getRouteUseCase = GetRouteUseCase(mapRepository);
    final searchPlaceUseCase = SearchPlaceUseCase(searchRepository);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => MapProvider(
            locationService: locationService,
            getRouteUseCase: getRouteUseCase,
            searchPlaceUseCase: searchPlaceUseCase,
          ),
        ),
      ],
      child: MaterialApp(debugShowCheckedModeBanner: false, home: MapPage()),
    );
  }
}
