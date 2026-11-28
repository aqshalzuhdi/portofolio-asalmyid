class User extends Model {
    table = "users";
    primaryKey = "id";
    timestamps = true;
    softDeletes = true;

    guarded = ["id"];

    hidden = [
        "password",
        "deleted_at",
    ];

    casts = {};
}
