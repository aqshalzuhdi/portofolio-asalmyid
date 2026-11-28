class Skill extends Model {
    // table = "skills";
    // primaryKey = "id";
    // timestamps = true;
    // softDeletes = true;

    guarded = ["id"];

    hidden = [
        "deleted_at",
    ];

    casts = {
        // is_active: "boolean",
        // metadata: "json",
    };

    // parent() {
    //     return this.belongsTo(ParentModel);
    // }

    // items() {
    //     return this.hasMany(ItemModel);
    // }
}
