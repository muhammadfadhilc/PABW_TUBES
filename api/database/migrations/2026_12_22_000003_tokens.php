<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\{DB,Schema};
return new class extends Migration {
    public function up(): void {
        Schema::create('rw_tokens', function ($table) {
            $table->id();
            $table->morphs('tokenable');
            $table->text('name');
            $table->string('token',64)->unique();
            $table->text('abilities')->nullable();
            $table->timestamp('last_used_at')->nullable();
            $table->timestamp('expires_at')->nullable();
            $table->timestamps();
        });
        if(DB::getDriverName()==='pgsql') DB::statement('ALTER TABLE rw_tokens ENABLE ROW LEVEL SECURITY');
    }
    public function down(): void { Schema::dropIfExists('rw_tokens'); }
};
