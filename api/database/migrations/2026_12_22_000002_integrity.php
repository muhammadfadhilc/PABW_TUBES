<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration {
    public function up(): void {
        foreach ([
            'rw_reports' => ['owner, status', 'worker, status', 'status, id'],
            'rw_events' => ['report_id, id', 'actor'],
            'rw_sessions' => ['user_id, expires'],
            'rw_support' => ['user_id'],
        ] as $table => $groups) {
            foreach ($groups as $i => $fields) {
                DB::statement("CREATE INDEX {$table}_lookup_{$i} ON {$table} ({$fields})");
            }
        }
        if (DB::getDriverName() !== 'pgsql') return;
        DB::statement("ALTER TABLE rw_users ADD CONSTRAINT rw_valid_user CHECK (role IN ('warga','super','admin','petugas','kepala') AND active IN (0,1))");
        DB::statement("ALTER TABLE rw_reports ADD CONSTRAINT rw_valid_location CHECK (lat BETWEEN -90 AND 90 AND lng BETWEEN -180 AND 180)");
        DB::statement("ALTER TABLE rw_reports ADD CONSTRAINT rw_valid_progress CHECK (progress BETWEEN 0 AND 100 AND version >= 1 AND ((status = 'Selesai') = (progress = 100)))");
        DB::statement("ALTER TABLE rw_reports ADD CONSTRAINT rw_valid_category CHECK (category IN ('Kerusakan jalan','Gangguan drainase tepi jalan','Kerusakan trotoar'))");
        foreach (['rw_reports','rw_events'] as $table) {
            DB::statement("ALTER TABLE {$table} ADD CONSTRAINT {$table}_valid_status CHECK (status IN ('Diajukan','Ditolak','Diverifikasi','Diprioritaskan','Diteruskan','Ditugaskan','Dalam Penanganan','Selesai'))");
        }
    }
};
