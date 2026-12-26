TASK 2 – DESIGN A ROBUST FARM AND FIELD CORE-DATA REPRESENTATION

1. Introduction

The farm and field core-data representation provides a structured method for organizing agricultural information. It establishes unique identification, attributes and relationships between farms and their fields.

2. Farm Entity

The Farm entity represents an individual agricultural farm.

Attribute| Description
farm_id| Unique farm identifier (Primary Key)
farm_name| Name of the farm
location| Geographical location
total_area_acres| Total registered farm area

3. Field Entity

The Field entity represents an individual field belonging to a farm.

Attribute| Description
field_id| Unique field identifier (Primary Key)
farm_id| Reference to the associated farm (Foreign Key)
field_name| Name of the field
area_acres| Area of the field
soil_type| Soil classification

4. Relationship Between Entities

The Farm and Field entities follow a One-to-Many (1:N) relationship.

One farm can contain multiple fields, while each field belongs to one farm.

The farm_id attribute in the Fields entity references the primary key of the Farms entity.

5. Keys and Constraints

- Primary Key: farm_id in Farms and field_id in Fields.
- Foreign Key: farm_id in Fields.
- Unique identification prevents duplicate farm and field records.
- Foreign-key validation ensures that every field references an existing farm.
- Positive area constraints ensure valid area values.
- Total field allocation must not exceed the registered farm area.

6. Conclusion

The proposed core-data representation establishes a reliable structure for managing farm and field information. Primary keys, foreign keys and validation constraints help maintain data consistency and integrity.