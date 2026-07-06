import 'package:hive/hive.dart';
import 'movie_model.dart';

@HiveType(typeId: 0)
class WatchlistItem {
  @HiveField(0)
  final int movieId;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String posterPath;

  @HiveField(3)
  final String? backdropPath;

  @HiveField(4)
  final String? overview;

  @HiveField(5)
  final String? releaseDate;

  WatchlistItem({
    required this.movieId,
    required this.title,
    required this.posterPath,
    this.backdropPath,
    this.overview,
    this.releaseDate,
  });

  factory WatchlistItem.fromMovie(Movie movie) {
    return WatchlistItem(
      movieId: movie.id,
      title: movie.title,
      posterPath: movie.posterPath,
      backdropPath: movie.backdropPath,
      overview: movie.overview,
      releaseDate: movie.releaseDate,
    );
  }
}

class WatchlistItemAdapter extends TypeAdapter<WatchlistItem> {
  @override
  final int typeId = 0;

  @override
  WatchlistItem read(BinaryReader reader) {
    return WatchlistItem(
      movieId: reader.readInt(),
      title: reader.readString(),
      posterPath: reader.readString(),
      backdropPath: reader.readString(),
      overview: reader.readString(),
      releaseDate: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, WatchlistItem obj) {
    writer.writeInt(obj.movieId);
    writer.writeString(obj.title);
    writer.writeString(obj.posterPath);
    writer.writeString(obj.backdropPath ?? '');
    writer.writeString(obj.overview ?? '');
    writer.writeString(obj.releaseDate ?? '');
  }
}
