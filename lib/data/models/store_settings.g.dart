// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store_settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class StoreSettingsAdapter extends TypeAdapter<StoreSettings> {
  @override
  final int typeId = 3;

  @override
  StoreSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StoreSettings(
      storeName: fields[0] as String,
      storeAddress: fields[1] as String?,
      storePhone: fields[2] as String?,
      logoPath: fields[3] as String?,
      currency: fields[4] as String,
      currencySymbol: fields[5] as String,
      language: fields[6] as String,
      defaultTaxPercentage: fields[7] as double,
      lowStockThreshold: fields[8] as int,
    );
  }

  @override
  void write(BinaryWriter writer, StoreSettings obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.storeName)
      ..writeByte(1)
      ..write(obj.storeAddress)
      ..writeByte(2)
      ..write(obj.storePhone)
      ..writeByte(3)
      ..write(obj.logoPath)
      ..writeByte(4)
      ..write(obj.currency)
      ..writeByte(5)
      ..write(obj.currencySymbol)
      ..writeByte(6)
      ..write(obj.language)
      ..writeByte(7)
      ..write(obj.defaultTaxPercentage)
      ..writeByte(8)
      ..write(obj.lowStockThreshold);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StoreSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
