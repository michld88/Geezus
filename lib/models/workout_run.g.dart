// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_run.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WorkoutRunAdapter extends TypeAdapter<WorkoutRun> {
  @override
  final int typeId = 0;

  @override
  WorkoutRun read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WorkoutRun(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      distanceKm: fields[2] as double,
      durationSec: fields[3] as int,
      steps: fields[4] as int,
      workoutType: fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, WorkoutRun obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.distanceKm)
      ..writeByte(3)
      ..write(obj.durationSec)
      ..writeByte(4)
      ..write(obj.steps)
      ..writeByte(5)
      ..write(obj.workoutType);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkoutRunAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
