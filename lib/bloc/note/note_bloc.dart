import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hsinote/enum/status_enum.dart';
import 'package:hsinote/model/note_model.dart';
import 'package:hsinote/service/note/note_service.dart';

part 'note_event.dart';
part 'note_state.dart';

class NoteBloc extends Bloc<NoteEvent, NoteState> {
  NoteBloc(this.service) : super(NoteState.initial()) {
    // AMBIL SEMUA NOTE
    on<GetNoteEvent>((event, emit) async {
      try {
        print('Fetching all notes...');
        emit(state.copyWith(status: StatusEnum.loading));

        await Future.delayed(
          const Duration(milliseconds: 300),
        ); // simulasi loading

        final notes = await service.notes();

        emit(state.copyWith(notes: notes, status: StatusEnum.success));
      } on Exception catch (e) {
        _handleNoteError(e, emit);
      }
    });

    // CREATE NOTE
    on<CreateNoteEvent>((event, emit) async {
      try {
        print('Creating note: ${event.title}');
        emit(state.copyWith(status: StatusEnum.loading));

        await Future.delayed(const Duration(milliseconds: 400));
        await service.create(content: event.content, title: event.title);

        emit(state.copyWith(status: StatusEnum.success));

        add(GetNoteEvent()); // refresh list setelah create
      } on Exception catch (e) {
        _handleNoteError(e, emit);
      }
    });

    // UPDATE NOTE
    on<UpdateNoteEvent>((event, emit) async {
      try {
        print('Updating note: ${event.id}');
        emit(state.copyWith(status: StatusEnum.loading));

        await Future.delayed(const Duration(milliseconds: 400));
        await service.update(
          id: event.id,
          content: event.content,
          title: event.title,
        );

        emit(state.copyWith(status: StatusEnum.success));

        add(GetNoteEvent()); // refresh list setelah update
      } on Exception catch (e) {
        _handleNoteError(e, emit);
      }
    });

    // DELETE NOTE
    on<DeleteNoteEvent>((event, emit) async {
      try {
        print('Deleting note: ${event.id}');
        emit(state.copyWith(status: StatusEnum.loading));

        await Future.delayed(const Duration(milliseconds: 300));
        await service.delete(event.id);

        emit(state.copyWith(status: StatusEnum.success));

        add(GetNoteEvent()); // refresh list setelah delete
      } on Exception catch (e) {
        _handleNoteError(e, emit);
      }
    });
  }

  final NoteService service;

  // Helper function untuk handle error biar catch block ga diulang
  void _handleNoteError(Exception e, Emitter<NoteState> emit) {
    print('Note operation error: $e');
    emit(state.copyWith(status: StatusEnum.failure, error: e));
  }
}
