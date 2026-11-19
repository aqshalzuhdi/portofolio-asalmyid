function create(sheet_name, payload) {
  if (payload.data == undefined) return { status: false, message: "Payload not suitable for this case" };

  var getSheet = sheet().getSheetByName(sheet_name);
  if (!getSheet) return { status: false, message: "sheet doesnt exists!" };

  var rows = sheetRows(sheet_name);
  var headers = rows[0];
  let data = payload.data;

  for (var i = 0; i < headers.length; i++) {
    var colName = headers[i];

    if (colName !== 'id' && colName.match(/_id$/)) {
      if (data.hasOwnProperty(colName)) {
        var fkValue = data[colName];

        if (fkValue === undefined || fkValue === null || fkValue === "") {
          return { status: false, message: "Column '" + colName + "' cannot be empty!" };
        }

        var propName = colName.replace(/_id$/, '');
        var targetSheetName = propName;

        if (propName.match(/[^aeiou]y$/i)) {
          targetSheetName = propName.replace(/y$/i, 'ies');
        } else {
          targetSheetName = propName + 's';
        }

        var targetSheet = sheet().getSheetByName(targetSheetName);
        if (!targetSheet) {
          targetSheetName = propName;
          targetSheet = sheet().getSheetByName(targetSheetName);
        }

        if (!targetSheet) {
          return { status: false, message: "Related table '" + targetSheetName + "' doesn't exist!" };
        }

        var relRows = sheetRows(targetSheetName);
        if (!relRows || relRows.length < 2) {
          return { status: false, message: "Data with " + colName + " = " + fkValue + " not found in " + targetSheetName };
        }

        var relHeaders = relRows[0];
        var relIdIdx = relHeaders.indexOf('id');
        var relDeletedIdx = relHeaders.indexOf('deleted_at');

        if (relIdIdx === -1) {
          return { status: false, message: "Column 'id' not found in related sheet " + targetSheetName };
        }

        var isFkFound = false;
        for (var r = 1; r < relRows.length; r++) {
          var rRow = relRows[r];

          if (rRow[relIdIdx].toString() === fkValue.toString()) {
            if (!withTrashed && relDeletedIdx !== -1 && rRow[relDeletedIdx] !== "") {
              break;
            }
            isFkFound = true;
            break;
          }
        }

        if (!isFkFound) {
          return { status: false, message: "Data with " + colName + " = " + fkValue + " not found in " + targetSheetName };
        }
      }
    }
  }

  var defId = 1;
  var idIndex = headers.indexOf('id');

  if (idIndex !== -1 && getSheet.getLastRow() > 1) {
    var idValues = getSheet.getRange(2, idIndex + 1, getSheet.getLastRow() - 1, 1).getValues();
    var maxId = 0;

    for (var r = 0; r < idValues.length; r++) {
      var currentId = parseInt(idValues[r][0], 10);
      if (!isNaN(currentId) && currentId > maxId) {
        maxId = currentId;
      }
    }

    defId = maxId + 1;
  }

  var values = [];

  for (var i = 0; i < headers.length; i++) {
    var colName = headers[i];

    if (colName === 'id') {
      values.push(defId);
    } else if (colName === 'created_at' || colName === 'updated_at') {
      values.push(new Date());
    } else if (colName === 'deleted_at') {
      values.push("");
    } else {
      if (data.hasOwnProperty(colName)) {
        values.push(data[colName]);
      } else {
        values.push("");
      }
    }
  }

  var newRow = getSheet.getLastRow() + 1;
  for (var i = 0; i < values.length; i++) {
    if (/^[0+]/.test(String(values[i]))) {
      getSheet.getRange(newRow, i + 1).setNumberFormat("@");
      values[i] = String(values[i]);
    }
  }

  getSheet.getRange(newRow, 1, 1, values.length).setValues([values]);

  data.id = defId;
  return { status: true, message: "Data successfully created!", data: data };
}

function read(sheet_name, flt = null, page = 1, per_page = null, sort = null) {
  var getSheet = sheet().getSheetByName(sheet_name);

  if (!getSheet) {
    return { status: false, message: "sheet doesnt exists!" };
  }

  var rows = sheetRows(sheet_name);
  var headers = rows[0] || [];

  var filters = flt ? Object.assign({}, flt) : {};
  var groupBy = filters.group_by || null;
  var withPassword = filters.with_password === true || String(filters.with_password) === "true";
  var withTrashed = filters.with_trashed === true || String(filters.with_trashed) === "true";
  var onlyTrashed = filters.only_trashed === true || String(filters.only_trashed) === "true";

  var includeDeleted = withTrashed || onlyTrashed;

  var normalizedColumns = [];
  var normalizedOrder = [];

  if (Array.isArray(filters.columns)) {
    normalizedColumns = filters.columns;
  } else {
    var columnIndexes = {};

    Object.keys(filters).forEach(function (key) {
      var match = key.match(/^columns\[(\d+)\]\[(.+)\]$/);

      if (!match) return;

      var index = parseInt(match[1], 10);
      var property = match[2];

      if (!columnIndexes[index]) {
        columnIndexes[index] = { search: {} };
      }

      if (property === "search][value") {
        columnIndexes[index].search.value = filters[key];
      } else if (property === "search][regex") {
        columnIndexes[index].search.regex = filters[key];
      } else {
        columnIndexes[index][property] = filters[key];
      }

      delete filters[key];
    });

    normalizedColumns = Object.keys(columnIndexes)
      .sort(function (a, b) {
        return Number(a) - Number(b);
      })
      .map(function (index) {
        return columnIndexes[index];
      });
  }

  filters.columns = normalizedColumns;

  if (Array.isArray(filters.order)) {
    normalizedOrder = filters.order;
  } else {
    var orderIndexes = {};

    Object.keys(filters).forEach(function (key) {
      var match = key.match(/^order\[(\d+)\]\[(column|dir|name)\]$/);

      if (!match) return;

      var index = parseInt(match[1], 10);
      var property = match[2];

      if (!orderIndexes[index]) {
        orderIndexes[index] = {};
      }

      orderIndexes[index][property] = filters[key];

      delete filters[key];
    });

    normalizedOrder = Object.keys(orderIndexes)
      .sort(function (a, b) {
        return Number(a) - Number(b);
      })
      .map(function (index) {
        return orderIndexes[index];
      });
  }

  var explicitSort =
    filters.sort !== undefined && String(filters.sort).trim() !== ""
      ? String(filters.sort).trim()
      : (sort !== null && sort !== undefined && String(sort).trim() !== ""
        ? String(sort).trim()
        : null);

  var sortBy = null;
  var sortDir = "DESC";

  if (explicitSort) {
    if (explicitSort.charAt(0) === "-") {
      sortDir = "DESC";
      sortBy = explicitSort.substring(1);
    } else {
      sortDir = "ASC";
      sortBy = explicitSort;
    }

  } else if (normalizedOrder.length > 0) {
    var orderConfig = normalizedOrder[0];
    var columnIndex = parseInt(orderConfig.column, 10);

    if (
      !isNaN(columnIndex) &&
      normalizedColumns[columnIndex]
    ) {
      var orderColumn = normalizedColumns[columnIndex];

      sortBy = orderColumn.data || orderColumn.name || null;

      sortDir = String(orderConfig.dir || "asc").toUpperCase() === "DESC"
        ? "DESC"
        : "ASC";
    }
  }

  if (!sortBy) {
    sortBy = "id";
    sortDir = "DESC";
  }

  var draw = parseInt(filters.draw, 10) || 0;

  var globalSearch = "";

  if (filters.search && typeof filters.search === "object") {
    globalSearch = filters.search.value || "";
  } else if (typeof filters.search === "string") {
    globalSearch = filters.search;
  } else if (filters["search[value]"] !== undefined) {
    globalSearch = filters["search[value]"];
  }

  var columnSearches = [];

  for (var c = 0; c < normalizedColumns.length; c++) {
    var column = normalizedColumns[c];

    if (
      column.searchable === false ||
      !column.search ||
      column.search.value === undefined ||
      column.search.value === ""
    ) {
      continue;
    }

    var searchColumn = column.data || column.name;

    if (!searchColumn) continue;

    columnSearches.push({
      column: searchColumn,
      value: column.search.value
    });
  }

  var paginationEnabled = false;
  if (filters.start !== undefined && filters.length !== undefined) {
    var start = Math.max(0, parseInt(filters.start) || 0);
    var length = parseInt(filters.length);

    if (length === -1) {
      paginationEnabled = false;
      page = null;
      per_page = null;
    } else if (length > 0) {
      paginationEnabled = true;
      page = Math.floor(start / length) + 1;
      per_page = length;
    }
  } else if (
    flt &&
    flt.page !== undefined &&
    flt.per_page !== undefined
  ) {
    paginationEnabled = true;
  }

  Object.keys(filters).forEach(function (key) {
    if (
      /^columns\[/.test(key) ||
      /^order\[/.test(key) ||
      /^search\[/.test(key)
    ) {
      delete filters[key];
    }
  });

  var systemKeys = [
    "action", "sheet", "route", "page", "per_page", "sort",
    "session", "draw", "start", "length", "search",
    "search[value]", "search[regex]", "columns", "order",
    "group_by", "with_password", "with_trashed", "only_trashed"
  ];

  for (var s = 0; s < systemKeys.length; s++) {
    delete filters[systemKeys[s]];
  }

  var customFilters = {};

  Object.keys(filters).forEach(function (key) {
    // Format: filter[salary][operator]
    //         filter[salary][value]
    var match = key.match(/^filter\[([^\]]+)\]\[(operator|value)\]$/);

    if (match) {
      var columnName = match[1];
      var property = match[2];

      if (!customFilters[columnName]) {
        customFilters[columnName] = {
          operator: "=",
          value: ""
        };
      }

      customFilters[columnName][property] = filters[key];

      delete filters[key];
      return;
    }

    // Format sederhana: filter[salary]=5000
    var simpleMatch = key.match(/^filter\[([^\]]+)\]$/);

    if (simpleMatch) {
      customFilters[simpleMatch[1]] = {
        operator: "=",
        value: filters[key]
      };

      delete filters[key];
      return;
    }

    customFilters[key] = filters[key];
  });

  for (var key in customFilters) {
    if (headers.indexOf(key) === -1) {
      return {
        status: false,
        message: "Column '" + key + "' doesn't exist in sheet " + sheet_name
      };
    }
  }

  for (var cs = 0; cs < columnSearches.length; cs++) {
    if (
      columnSearches[cs].column.indexOf(".") === -1 &&
      headers.indexOf(columnSearches[cs].column) === -1
    ) {
      return {
        status: false,
        message: "Search column '" + columnSearches[cs].column + "' doesn't exist!"
      };
    }
  }

  var searchableColumns = [];
  var relationSearchColumns = [];

  if (Array.isArray(normalizedColumns) && normalizedColumns.length > 0) {
    for (var sc = 0; sc < normalizedColumns.length; sc++) {
      var searchColumn = normalizedColumns[sc];

      if (searchColumn.searchable === false) continue;

      var searchColumnName = searchColumn.data || searchColumn.name;

      if (!searchColumnName) continue;

      if (searchColumnName.indexOf(".") !== -1) {
        relationSearchColumns.push(searchColumnName);
        continue;
      }

      var searchColumnIndex = headers.indexOf(searchColumnName);

      if (
        searchColumnIndex !== -1 &&
        searchColumnName !== "password" &&
        searchColumnName !== "deleted_at"
      ) {
        searchableColumns.push(searchColumnIndex);
      }
    }
  } else {
    for (var h = 0; h < headers.length; h++) {
      if (headers[h] !== "password" && headers[h] !== "deleted_at") {
        searchableColumns.push(h);
      }
    }
  }

  if (searchableColumns.length === 0 && relationSearchColumns.length === 0) {
    for (var h = 0; h < headers.length; h++) {
      if (headers[h] !== "password" && headers[h] !== "deleted_at") {
        searchableColumns.push(h);
      }
    }
  }

  if (rows.length < 2) {
    return {
      status: true,
      draw: draw,
      data: [],
      recordsTotal: 0,
      recordsFiltered: 0,
      meta: {
        current_page: 1,
        last_page: 1,
        per_page: per_page || 0,
        total: 0
      }
    };
  }

  var belongsToConfigs = [];
  var MAX_DEPTH = 3;

  function buildBelongsToMap(targetSheetName, currentDepth) {
    if (currentDepth > MAX_DEPTH) return null;

    var relRows = sheetRows(targetSheetName);
    if (!relRows || relRows.length < 2) return null;

    var relHeaders = relRows[0];
    var relIdIdx = relHeaders.indexOf('id');
    var relDeletedIdx = relHeaders.indexOf('deleted_at');

    if (relIdIdx === -1) return null;

    var nestedConfigs = [];
    for (var nh = 0; nh < relHeaders.length; nh++) {
      var nCol = relHeaders[nh];

      if (nCol !== 'id' && nCol.match(/_id$/)) {
        var nPropName = nCol.replace(/_id$/, '');
        var nTargetSheetName = nPropName.match(/[^aeiou]y$/i) ? nPropName.replace(/y$/i, 'ies') : nPropName + 's';

        if (!sheet().getSheetByName(nTargetSheetName)) {
          nTargetSheetName = nPropName;
        }

        if (sheet().getSheetByName(nTargetSheetName)) {
          var nestedMap = buildBelongsToMap(nTargetSheetName, currentDepth + 1);
          if (nestedMap) {
            nestedConfigs.push({
              colIndex: nh,
              propName: nPropName,
              lookupMap: nestedMap
            });
          }
        }
      }
    }

    var lookupMap = {};
    for (var r = 1; r < relRows.length; r++) {
      var rRow = relRows[r];
      if (!includeDeleted && relDeletedIdx !== -1 && rRow[relDeletedIdx] !== "") continue;

      var rObj = {};
      for (var rh = 0; rh < relHeaders.length; rh++) {
        var rKey = relHeaders[rh];
        if (rKey === 'password' || (rKey === 'deleted_at' && !includeDeleted)) continue;
        rObj[rKey] = rRow[rh];
      }

      for (var nbc = 0; nbc < nestedConfigs.length; nbc++) {
        var nbConfig = nestedConfigs[nbc];
        var nFkValue = rRow[nbConfig.colIndex];
        var nFkStr = (nFkValue !== null && nFkValue !== undefined) ? nFkValue.toString() : "";

        rObj[nbConfig.propName] = nbConfig.lookupMap[nFkStr] || null;
      }

      lookupMap[rRow[relIdIdx].toString()] = rObj;
    }

    return lookupMap;
  }

  for (var h = 0; h < headers.length; h++) {
    var col = headers[h];

    if (col !== 'id' && col.match(/_id$/)) {
      var propName = col.replace(/_id$/, '');
      var rootTargetSheetName = propName.match(/[^aeiou]y$/i) ? propName.replace(/y$/i, 'ies') : propName + 's';

      if (!sheet().getSheetByName(rootTargetSheetName)) {
        rootTargetSheetName = propName;
      }

      if (sheet().getSheetByName(rootTargetSheetName)) {
        var finalLookupMap = buildBelongsToMap(rootTargetSheetName, 1);

        if (finalLookupMap) {
          belongsToConfigs.push({
            colIndex: h,
            propName: propName,
            lookupMap: finalLookupMap
          });
        }
      }
    }
  }

  function getSingularSheetName(sheetName) {
    if (sheetName.match(/ies$/i)) {
      return sheetName.replace(/ies$/i, "y");
    }

    if (sheetName.match(/s$/i)) {
      return sheetName.replace(/s$/i, "");
    }

    return sheetName;
  }

  function hydrateHasMany(records, parentSheetName, allSheets, sheetCache, depth, maxDepth) {
    if (!Array.isArray(records) || records.length === 0) {
      return records;
    }

    depth = depth || 1;
    maxDepth = maxDepth || 3;

    if (depth > maxDepth) {
      return records;
    }

    var parentSingular = getSingularSheetName(parentSheetName);
    var expectedFk = parentSingular + "_id";

    var allChildren = [];

    for (var s = 0; s < allSheets.length; s++) {
      var childSheetName = allSheets[s].getName();

      if (childSheetName === parentSheetName) {
        continue;
      }

      var childRows = sheetCache[childSheetName];

      if (!childRows) {
        childRows = sheetRows(childSheetName);
        sheetCache[childSheetName] = childRows;
      }

      if (!childRows || childRows.length === 0) {
        continue;
      }

      var childHeaders = childRows[0];
      var fkIndex = childHeaders.indexOf(expectedFk);

      if (fkIndex === -1) {
        continue;
      }

      var deletedIndex = childHeaders.indexOf("deleted_at");
      var childGroupMap = {};

      // Build child objects dan kelompokkan berdasarkan FK
      for (var cr = 1; cr < childRows.length; cr++) {
        var cRow = childRows[cr];

        if (
          !includeDeleted &&
          deletedIndex !== -1 &&
          cRow[deletedIndex] !== "" &&
          cRow[deletedIndex] !== null &&
          cRow[deletedIndex] !== undefined
        ) {
          continue;
        }

        var fkValue = cRow[fkIndex];

        if (
          fkValue === null ||
          fkValue === undefined ||
          fkValue === ""
        ) {
          continue;
        }

        var fkStr = String(fkValue);

        var cObj = {};

        for (var ch = 0; ch < childHeaders.length; ch++) {
          var cKey = childHeaders[ch];

          if (cKey === "password" || (cKey === "deleted_at" && !includeDeleted)) {
            continue;
          }

          cObj[cKey] = cRow[ch];
        }

        if (!childGroupMap[fkStr]) {
          childGroupMap[fkStr] = [];
        }

        childGroupMap[fkStr].push(cObj);
      }

      var hasDisplayOrder = childHeaders.indexOf("display_order") !== -1;

      var sortColumn = hasDisplayOrder ? "display_order" : "id";
      var sortDirection = hasDisplayOrder ? 1 : -1;

      Object.keys(childGroupMap).forEach(function (groupKey) {
        childGroupMap[groupKey].sort(function (a, b) {
          var valueA = a[sortColumn];
          var valueB = b[sortColumn];

          var emptyA =
            valueA === null ||
            valueA === undefined ||
            String(valueA).trim() === "";

          var emptyB =
            valueB === null ||
            valueB === undefined ||
            String(valueB).trim() === "";

          if (emptyA && emptyB) return 0;
          if (emptyA) return 1;
          if (emptyB) return -1;

          var strA = String(valueA).trim();
          var strB = String(valueB).trim();

          var numericPattern = /^-?\d+(?:\.\d+)?$/;

          if (
            numericPattern.test(strA) &&
            numericPattern.test(strB)
          ) {
            return (Number(strA) - Number(strB)) * sortDirection;
          }

          strA = strA.toLowerCase();
          strB = strB.toLowerCase();

          if (strA < strB) return -1 * sortDirection;
          if (strA > strB) return 1 * sortDirection;

          return 0;
        });
      });

      // Attach child records ke parent
      records.forEach(function (parent) {
        var parentId = parent.id;

        var parentKey =
          parentId !== null && parentId !== undefined
            ? String(parentId)
            : "";

        var children = childGroupMap[parentKey] || [];

        parent[childSheetName] = children;

        children.forEach(function (child) {
          allChildren.push(child);
        });
      });
    }

    if (allChildren.length > 0) {
      // Setiap child sheet diproses berdasarkan nama sheet asalnya.
      for (var s = 0; s < allSheets.length; s++) {
        var childSheetName = allSheets[s].getName();

        var childSingular = getSingularSheetName(childSheetName);
        var childFk = childSingular + "_id";

        var belongsToParent = false;

        for (var r = 0; r < records.length; r++) {
          if (
            records[r][childSheetName] &&
            records[r][childSheetName].length > 0
          ) {
            belongsToParent = true;
            break;
          }
        }

        if (!belongsToParent) {
          continue;
        }

        var nestedRecords = [];

        records.forEach(function (parent) {
          var children = parent[childSheetName] || [];

          children.forEach(function (child) {
            nestedRecords.push(child);
          });
        });

        if (nestedRecords.length > 0) {
          hydrateHasMany(
            nestedRecords,
            childSheetName,
            allSheets,
            sheetCache,
            depth + 1,
            maxDepth
          );
        }
      }
    }

    return records;
  }

  var sortParts = sortBy.split(".");
  var isValidSort = headers.indexOf(sortParts[0]) !== -1;

  if (!isValidSort && sortParts.length > 1) {
    isValidSort = belongsToConfigs.some(function (config) {
      return config.propName === sortParts[0];
    });
  }

  if (!isValidSort) {
    return {
      status: false,
      message: "Sort column '" + sortBy + "' doesn't exist!"
    };
  }

  var data = [];
  var deletedAtIndex = headers.indexOf('deleted_at');
  var recordsTotal = 0;

  for (var i = 1; i < rows.length; i++) {
    var row = rows[i];

    var isDeleted = deletedAtIndex !== -1 &&
      row[deletedAtIndex] !== "" &&
      row[deletedAtIndex] !== null &&
      row[deletedAtIndex] !== undefined;

    // BLOK INI YANG DIUBAH
    if (onlyTrashed) {
      if (!isDeleted) continue;
    } else if (!withTrashed && isDeleted) {
      continue;
    }

    recordsTotal++;

    var isMatch = true;

    if (globalSearch !== "") {
      var globalMatch = false;

      for (var gs = 0; gs < searchableColumns.length; gs++) {
        var searchIndex = searchableColumns[gs];

        if (isSearchMatch(row[searchIndex], globalSearch)) {
          globalMatch = true;
          break;
        }
      }

      if (!globalMatch) {
        for (var rs = 0; rs < relationSearchColumns.length; rs++) {
          var relationValue = getRelationValue(
            belongsToConfigs,
            row,
            relationSearchColumns[rs]
          );

          if (isSearchMatch(relationValue, globalSearch)) {
            globalMatch = true;
            break;
          }
        }
      }

      if (!globalMatch) {
        isMatch = false;
      }
    }

    if (isMatch && columnSearches.length > 0) {
      for (var cs = 0; cs < columnSearches.length; cs++) {
        var searchConfig = columnSearches[cs];
        var searchValue;

        if (searchConfig.column.indexOf(".") !== -1) {
          searchValue = getRelationValue(belongsToConfigs, row, searchConfig.column);
        } else {
          var searchIndex = headers.indexOf(searchConfig.column);
          searchValue = searchIndex !== -1 ? row[searchIndex] : null;
        }

        if (!isSearchMatch(searchValue, searchConfig.value)) {
          isMatch = false;
          break;
        }
      }
    }

    if (isMatch && Object.keys(customFilters).length > 0) {
      for (var fltKey in customFilters) {
        var colIndex = headers.indexOf(fltKey);

        if (colIndex === -1) {
          isMatch = false;
          break;
        }

        var cellValue = row[colIndex];
        var fltCondition = customFilters[fltKey];

        var operator = "=";
        var fltValue = fltCondition;

        if (typeof fltCondition === "object" && fltCondition !== null) {
          operator = String(fltCondition.operator || "=").toUpperCase();
          fltValue = fltCondition.value;
        }

        if (
          cellValue === null || cellValue === undefined ||
          fltValue === null || fltValue === undefined
        ) {
          isMatch = false;
          break;
        }

        var cellNum = parseFloat(cellValue);
        var fltNum = parseFloat(fltValue);

        var isNum =
          !isNaN(cellNum) &&
          !isNaN(fltNum) &&
          String(cellValue).trim() !== "" &&
          String(fltValue).trim() !== "";

        var cellStr = String(cellValue).toLowerCase();
        var fltStr = String(fltValue).toLowerCase();

        switch (operator) {
          case "=":
            if (String(cellValue) !== String(fltValue)) {
              isMatch = false;
            }
            break;

          case "!=":
            if (String(cellValue) === String(fltValue)) {
              isMatch = false;
            }
            break;

          case ">":
            if (isNum ? cellNum <= fltNum : cellValue <= fltValue) {
              isMatch = false;
            }
            break;

          case ">=":
            if (isNum ? cellNum < fltNum : cellValue < fltValue) {
              isMatch = false;
            }
            break;

          case "<":
            if (isNum ? cellNum >= fltNum : cellValue >= fltValue) {
              isMatch = false;
            }
            break;

          case "<=":
            if (isNum ? cellNum > fltNum : cellValue > fltValue) {
              isMatch = false;
            }
            break;

          case "LIKE":
            if (cellStr.indexOf(fltStr) === -1) {
              isMatch = false;
            }
            break;

          default:
            isMatch = false;
        }

        if (!isMatch) break;
      }
    }

    if (!isMatch) continue;

    var obj = {};
    for (var j = 0; j < headers.length; j++) {
      var key = headers[j];

      if (key === 'password' && !withPassword) {
        continue;
      }

      if (key === 'deleted_at' && !includeDeleted) {
        continue;
      }

      obj[key] = row[j];
    }

    for (var bc = 0; bc < belongsToConfigs.length; bc++) {
      var bConfig = belongsToConfigs[bc];
      var fkValue = row[bConfig.colIndex];
      var fkStr = (fkValue !== null && fkValue !== undefined) ? fkValue.toString() : "";

      obj[bConfig.propName] = bConfig.lookupMap[fkStr] || null;
    }

    data.push(obj);
  }

  function getSortValue(object, path) {
    var parts = path.split(".");
    var value = object;

    for (var i = 0; i < parts.length; i++) {
      if (value === null || value === undefined) {
        return null;
      }

      value = value[parts[i]];
    }

    return value;
  }

  function compareSortValues(a, b, direction) {
    var multiplier = direction === "DESC" ? -1 : 1;

    if (a === null || a === undefined || a === "") {
      if (b === null || b === undefined || b === "") return 0;
      return 1;
    }

    if (b === null || b === undefined || b === "") {
      return -1;
    }

    var strA = String(a).trim();
    var strB = String(b).trim();

    var numericPattern = /^-?\d+(?:\.\d+)?$/;

    var isNumeric =
      numericPattern.test(strA) &&
      numericPattern.test(strB);

    if (isNumeric) {
      var numA = Number(strA);
      var numB = Number(strB);

      if (numA < numB) return -1 * multiplier;
      if (numA > numB) return 1 * multiplier;

      return 0;
    }

    var dateA = parseDateValue(a);
    var dateB = parseDateValue(b);

    if (dateA !== null && dateB !== null) {
      if (dateA < dateB) return -1 * multiplier;
      if (dateA > dateB) return 1 * multiplier;

      return 0;
    }

    strA = strA.toLowerCase();
    strB = strB.toLowerCase();

    if (strA < strB) return -1 * multiplier;
    if (strA > strB) return 1 * multiplier;

    return 0;
  }

  if (data.length > 0) {
    data.sort(function (a, b) {
      var valA = getSortValue(a, sortBy);
      var valB = getSortValue(b, sortBy);

      return compareSortValues(valA, valB, sortDir);
    });
  }

  if (groupBy && data.length > 0) {
    var groupedMap = {};
    var groupedData = [];
    var keys = groupBy.split('.');

    for (var g = 0; g < data.length; g++) {
      var item = data[g];

      var groupVal = item;
      for (var k = 0; k < keys.length; k++) {
        if (groupVal === null || groupVal === undefined) break;
        groupVal = groupVal[keys[k]];
      }

      var groupKeyStr = (groupVal !== null && groupVal !== undefined) ? String(groupVal).trim() : "Unknown";

      if (!groupedMap[groupKeyStr]) {
        var newGroup = {
          group_key: groupKeyStr,
          items: []
        };

        if (keys.length > 1) {
          var relationName = keys[0];
          newGroup[relationName] = item[relationName] || {};
        }

        groupedMap[groupKeyStr] = newGroup;
        groupedData.push(newGroup);
      }

      if (keys.length > 1) {
        var cleanItem = Object.assign({}, item);
        delete cleanItem[keys[0]];
        groupedMap[groupKeyStr].items.push(cleanItem);
      } else {
        groupedMap[groupKeyStr].items.push(item);
      }
    }

    for (var i = 0; i < groupedData.length; i++) {
      groupedData[i].items.sort(function (a, b) {
        var idA = parseInt(a.id, 10) || 0;
        var idB = parseInt(b.id, 10) || 0;

        return idB - idA;
      });
    }

    data = groupedData;
  }

  var total = data.length;
  var currentPage = paginationEnabled ? parseInt(page) : 1;
  var itemsPerPage = paginationEnabled ? parseInt(per_page) : total;
  var lastPage = 1;

  var allSheets = sheet().getSheets();

  if (paginationEnabled) {
    if (isNaN(currentPage) || currentPage < 1 || isNaN(itemsPerPage) || itemsPerPage < 1) {
      return {
        status: false,
        message: "Invalid pagination parameters."
      };
    }

    lastPage = Math.ceil(total / itemsPerPage);

    if (currentPage > lastPage && total > 0) {
      return {
        status: false,
        message: "Page not found or out of bounds.",
        meta: {
          current_page: currentPage,
          last_page: lastPage,
          per_page: itemsPerPage,
          total: total
        }
      };
    }

    var startIndex = (currentPage - 1) * itemsPerPage;
    var endIndex = startIndex + itemsPerPage;

    data = data.slice(startIndex, endIndex);
  }

  // Automatic nested hasMany relationship
  if (data.length > 0) {
    var sheetCache = {};

    if (groupBy) {
      // Jika hasil berupa grouped data, hydrate record di dalam items.
      data.forEach(function (group) {
        if (group.items && group.items.length > 0) {
          hydrateHasMany(
            group.items,
            sheet_name,
            allSheets,
            sheetCache,
            1,
            3
          );
        }
      });
    } else {
      hydrateHasMany(
        data,
        sheet_name,
        allSheets,
        sheetCache,
        1,
        3
      );
    }
  }

  return {
    status: true,
    draw: draw,
    data: data,
    recordsTotal: recordsTotal,
    recordsFiltered: total,
    meta: {
      current_page: currentPage,
      last_page: lastPage,
      per_page: itemsPerPage,
      total: total
    }
  }
}

function update(sheet_name, payload) {
  if (payload.data == undefined) return { status: false, message: "Payload not suitable for this case" };

  var getSheet = sheet().getSheetByName(sheet_name);
  if (!getSheet) return { status: false, message: "sheet doesnt exists!" };

  var rows = sheetRows(sheet_name);
  if (rows.length < 2) return { status: false, message: "Data doesn't exist!" };

  var headers = rows[0];
  let data = payload.data;

  var deletedAtIndex = headers.indexOf('deleted_at');

  var idIndex = headers.indexOf('id');
  if (idIndex === -1) return { status: false, message: "column id not found" };

  for (var i = 0; i < headers.length; i++) {
    var colName = headers[i];
    if (colName !== 'id' && colName.match(/_id$/)) {
      if (data.hasOwnProperty(colName)) {
        var fkValue = data[colName];

        if (fkValue === undefined || fkValue === null || fkValue === "") {
          return { status: false, message: "Column '" + colName + "' cannot be empty!" };
        }

        var propName = colName.replace(/_id$/, '');
        var targetSheetName = propName;

        if (propName.match(/[^aeiou]y$/i)) {
          targetSheetName = propName.replace(/y$/i, 'ies');
        } else {
          targetSheetName = propName + 's';
        }

        var targetSheet = sheet().getSheetByName(targetSheetName);
        if (!targetSheet) {
          targetSheetName = propName;
          targetSheet = sheet().getSheetByName(targetSheetName);
        }

        if (!targetSheet) {
          return { status: false, message: "Related table '" + targetSheetName + "' doesn't exist!" };
        }

        var relRows = sheetRows(targetSheetName);
        if (!relRows || relRows.length < 2) {
          return { status: false, message: "Data with " + colName + " = " + fkValue + " not found in " + targetSheetName };
        }

        var relHeaders = relRows[0];
        var relIdIdx = relHeaders.indexOf('id');
        var relDeletedIdx = relHeaders.indexOf('deleted_at');

        if (relIdIdx === -1) {
          return { status: false, message: "Column 'id' not found in related sheet " + targetSheetName };
        }

        var isFkFound = false;
        for (var r = 1; r < relRows.length; r++) {
          var rRow = relRows[r];

          if (rRow[relIdIdx].toString() === fkValue.toString()) {
            if (!withTrashed && relDeletedIdx !== -1 && rRow[relDeletedIdx] !== "") {
              break;
            }
            isFkFound = true;
            break;
          }
        }

        if (!isFkFound) {
          return { status: false, message: "Data with " + colName + " = " + fkValue + " not found in " + targetSheetName };
        }
      }
    }
  }

  for (var i = 1; i < rows.length; i++) {
    if (rows[i][idIndex] == data.id) {
      if (deletedAtIndex !== -1 && rows[i][deletedAtIndex] !== "") return { status: false, message: "Data not available or deleted." }

      for (var key in data) {
        if (key !== 'id') {
          var colIndex = headers.indexOf(key);

          if (key == 'deleted_at') continue;

          if (colIndex !== -1) {
            var cell = getSheet.getRange(i + 1, colIndex + 1);

            if (/^[0+]/.test(String(data[key]))) {
              cell.setNumberFormat("@");
              cell.setValue(String(data[key]));
            } else {
              cell.setValue(data[key]);
            }
          }
        }
      }

      var updatedAtIndex = headers.indexOf('updated_at');
      if (updatedAtIndex !== -1) {
        getSheet.getRange(i + 1, updatedAtIndex + 1).setValue(new Date());
      }

      return { status: true, message: "Data successfully updated!" };
    }
  }

  return { status: false, message: "Data not available." };
}

function destroy(sheet_name, id) {
  var getSheet = sheet().getSheetByName(sheet_name);
  if (!getSheet) return { status: false, message: "sheet doesnt exists!" };

  var rows = sheetRows(sheet_name);
  if (rows.length < 2) return { status: false, message: "Data not doesn't exist!" };

  var headers = rows[0];

  var deletedAtIndex = headers.indexOf('deleted_at');

  var idIndex = headers.indexOf('id');

  for (var i = 1; i < rows.length; i++) {
    if (rows[i][idIndex] == id) {
      if (deletedAtIndex !== -1 && rows[i][deletedAtIndex] !== "") return { status: false, message: "Data not available or deleted." }

      var deletedAtIndex = headers.indexOf('deleted_at');
      if (deletedAtIndex !== -1) {
        getSheet.getRange(i + 1, deletedAtIndex + 1).setValue(new Date());
        return { status: true, message: "Data has been deleted!" };
      } else {
        getSheet.deleteRow(i + 1);
        return { status: true, message: "Data successfully permantly deleted!" };
      }
    }
  }

  return { status: false, message: "Data not available" };
}