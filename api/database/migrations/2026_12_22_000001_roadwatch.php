<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\{DB,Schema};
return new class extends Migration {
 public function up(): void {
  Schema::create('rw_users',function($t){
   $t->id(); $t->string('name'); $t->string('email')->unique(); $t->string('password'); $t->string('role'); $t->integer('active')->default(1);
  });
  Schema::create('rw_sessions',function($t){
   $t->string('token')->primary(); $t->foreignId('user_id')->constrained('rw_users'); $t->timestamp('expires');
  });
  Schema::create('rw_reports',function($t){
   $t->id(); $t->foreignId('owner')->constrained('rw_users'); $t->foreignId('worker')->nullable()->constrained('rw_users');
   foreach(['category','address','landmark','status'] as $key) $t->string($key);
   $t->text('description'); $t->double('lat'); $t->double('lng'); $t->integer('version')->default(1); $t->integer('progress')->default(0); $t->timestamps();
  });
  Schema::create('rw_events',function($t){
   $t->id(); $t->foreignId('report_id')->constrained('rw_reports')->cascadeOnDelete(); $t->foreignId('actor')->constrained('rw_users'); $t->string('status'); $t->text('note'); $t->longText('photo')->nullable(); $t->timestamp('created_at');
  });
  Schema::create('rw_support',function($t){
   $t->foreignId('report_id')->constrained('rw_reports')->cascadeOnDelete(); $t->foreignId('user_id')->constrained('rw_users'); $t->unique(['report_id','user_id']);
  });
  if(DB::getDriverName()==='pgsql'){
   foreach(['users','sessions','reports','events','support','migrations'] as $table)
    DB::statement("ALTER TABLE rw_$table ENABLE ROW LEVEL SECURITY");
  }
 }
};
