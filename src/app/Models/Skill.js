class Skill extends Model {
    table = "skills";
    primaryKey = "id";
    timestamps = true;
    softDeletes = true;

    guarded = ["id"];

    hidden = [
        "deleted_at",
    ];

    casts = {};
}
