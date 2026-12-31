import 'package:serverpod_test_server/test_util/test_serverpod.dart';
import 'package:test/test.dart';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_database/serverpod_database.dart';

void main() {
  late Session session;
  setUpAll(() async {
    session = await IntegrationTestServer().session();
  });
  tearDownAll(() => session.close());

  group(
    'Given declared ObjectWithVector class when analyzing database schema',
    () {
      late List<IndexDefinition> indexes;

      setUpAll(() async {
        var databaseDefinition = await session.db.analyzer.analyze();

        var vectorTable = databaseDefinition.tables.firstWhere(
          (table) => table.name == 'object_with_vector',
        );

        indexes = vectorTable.indexes;
      });

      test(
        'then the implicitly declared vector index exists with default type "hnsw".',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'vector_index_default',
          );

          expect(index.type, 'hnsw');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'vector');
        },
      );

      test(
        'then the explicitly declared "hnsw" vector index exists with correct type.',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'vector_index_hnsw',
          );

          expect(index.type, 'hnsw');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'vectorIndexedHnsw');
          expect(index.vectorDistanceFunction, VectorDistanceFunction.l2);
          expect(index.parameters, isNull);
        },
      );

      test(
        'then the explicitly declared "hnsw" vector index with parameters exists with correct type and parameters.',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'vector_index_hnsw_with_params',
          );

          expect(index.type, 'hnsw');
          expect(index.elements.length, 1);
          expect(
            index.elements.first.definition,
            'vectorIndexedHnswWithParams',
          );
          expect(index.vectorDistanceFunction, VectorDistanceFunction.cosine);
          expect(index.parameters, {'m': '64', 'ef_construction': '200'});
        },
      );

      test(
        'then the explicitly declared "ivfflat" vector index exists with correct type.',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'vector_index_ivfflat',
          );

          expect(index.type, 'ivfflat');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'vectorIndexedIvfflat');
          expect(index.vectorDistanceFunction, VectorDistanceFunction.l2);
          expect(index.parameters, isNull);
        },
      );

      test(
        'then the explicitly declared "ivfflat" vector index with parameters exists with correct type and parameters.',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'vector_index_ivfflat_with_params',
          );

          expect(index.type, 'ivfflat');
          expect(index.elements.length, 1);
          expect(
            index.elements.first.definition,
            'vectorIndexedIvfflatWithParams',
          );
          expect(
            index.vectorDistanceFunction,
            VectorDistanceFunction.innerProduct,
          );
          expect(index.parameters, {'lists': '300'});
        },
      );
    },
  );

  group(
    'Given declared ObjectWithHalfVector class when analyzing database schema',
    () {
      late List<IndexDefinition> indexes;

      setUpAll(() async {
        var databaseDefinition = await session.db.analyzer.analyze();

        var halfVectorTable = databaseDefinition.tables.firstWhere(
          (table) => table.name == 'object_with_half_vector',
        );

        indexes = halfVectorTable.indexes;
      });

      test(
        'then the implicitly declared half vector index exists with default type "hnsw".',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'half_vector_index_default',
          );

          expect(index.type, 'hnsw');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'halfVector');
        },
      );

      test(
        'then the explicitly declared "hnsw" half vector index exists with correct type.',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'half_vector_index_hnsw',
          );

          expect(index.type, 'hnsw');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'halfVectorIndexedHnsw');
          expect(index.vectorDistanceFunction, VectorDistanceFunction.l2);
          expect(index.parameters, isNull);
        },
      );

      test(
        'then the explicitly declared "hnsw" half vector index with parameters exists with correct type and parameters.',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'half_vector_index_hnsw_with_params',
          );

          expect(index.type, 'hnsw');
          expect(index.elements.length, 1);
          expect(
            index.elements.first.definition,
            'halfVectorIndexedHnswWithParams',
          );
          expect(index.vectorDistanceFunction, VectorDistanceFunction.l2);
          expect(index.parameters, {'m': '64', 'ef_construction': '200'});
        },
      );

      test(
        'then the explicitly declared "ivfflat" half vector index exists with correct type.',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'half_vector_index_ivfflat',
          );

          expect(index.type, 'ivfflat');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'halfVectorIndexedIvfflat');
          expect(index.vectorDistanceFunction, VectorDistanceFunction.l2);
          expect(index.parameters, isNull);
        },
      );

      test(
        'then the explicitly declared "ivfflat" half vector index with parameters exists with correct type and parameters.',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'half_vector_index_ivfflat_with_params',
          );

          expect(index.type, 'ivfflat');
          expect(index.elements.length, 1);
          expect(
            index.elements.first.definition,
            'halfVectorIndexedIvfflatWithParams',
          );
          expect(index.vectorDistanceFunction, VectorDistanceFunction.cosine);
          expect(index.parameters, {'lists': '300'});
        },
      );
    },
  );

  group(
    'Given declared ObjectWithSparseVector class when analyzing database schema',
    () {
      late List<IndexDefinition> indexes;

      setUpAll(() async {
        var databaseDefinition = await session.db.analyzer.analyze();

        var sparseVectorTable = databaseDefinition.tables.firstWhere(
          (table) => table.name == 'object_with_sparse_vector',
        );

        indexes = sparseVectorTable.indexes;
      });

      test(
        'then the implicitly declared sparse vector index exists with default type "hnsw".',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'sparse_vector_index_default',
          );

          expect(index.type, 'hnsw');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'sparseVector');
        },
      );

      test(
        'then the explicitly declared "hnsw" sparse vector index exists with correct type.',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'sparse_vector_index_hnsw',
          );

          expect(index.type, 'hnsw');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'sparseVectorIndexedHnsw');
          expect(index.vectorDistanceFunction, VectorDistanceFunction.l2);
          expect(index.parameters, isNull);
        },
      );

      test(
        'then the explicitly declared "hnsw" sparse vector index with parameters exists with correct type and parameters.',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'sparse_vector_index_hnsw_with_params',
          );

          expect(index.type, 'hnsw');
          expect(index.elements.length, 1);
          expect(
            index.elements.first.definition,
            'sparseVectorIndexedHnswWithParams',
          );
          expect(index.vectorDistanceFunction, VectorDistanceFunction.l1);
          expect(index.parameters, {'m': '64', 'ef_construction': '200'});
        },
      );
    },
  );

  group('Given declared ObjectWithBit class when analyzing database schema', () {
    late List<IndexDefinition> indexes;

    setUpAll(() async {
      var databaseDefinition = await session.db.analyzer.analyze();

      var bitTable = databaseDefinition.tables.firstWhere(
        (table) => table.name == 'object_with_bit',
      );

      indexes = bitTable.indexes;
    });

    test(
      'then the implicitly declared bit index exists with default type "hnsw".',
      () {
        var index = indexes.firstWhere(
          (idx) => idx.indexName == 'bit_index_default',
        );

        expect(index.type, 'hnsw');
        expect(index.elements.length, 1);
        expect(index.elements.first.definition, 'bit');
      },
    );

    test(
      'then the explicitly declared "hnsw" bit index exists with correct type.',
      () {
        var index = indexes.firstWhere(
          (idx) => idx.indexName == 'bit_index_hnsw',
        );

        expect(index.type, 'hnsw');
        expect(index.elements.length, 1);
        expect(index.elements.first.definition, 'bitIndexedHnsw');
        expect(index.vectorDistanceFunction, VectorDistanceFunction.hamming);
        expect(index.parameters, isNull);
      },
    );

    test(
      'then the explicitly declared "hnsw" bit index with parameters exists with correct type and parameters.',
      () {
        var index = indexes.firstWhere(
          (idx) => idx.indexName == 'bit_index_hnsw_with_params',
        );

        expect(index.type, 'hnsw');
        expect(index.elements.length, 1);
        expect(index.elements.first.definition, 'bitIndexedHnswWithParams');
        expect(index.vectorDistanceFunction, VectorDistanceFunction.jaccard);
        expect(index.parameters, {'m': '64', 'ef_construction': '200'});
      },
    );

    test(
      'then the explicitly declared "ivfflat" bit index exists with correct type.',
      () {
        var index = indexes.firstWhere(
          (idx) => idx.indexName == 'bit_index_ivfflat',
        );

        expect(index.type, 'ivfflat');
        expect(index.elements.length, 1);
        expect(index.elements.first.definition, 'bitIndexedIvfflat');
        expect(index.vectorDistanceFunction, VectorDistanceFunction.hamming);
        expect(index.parameters, isNull);
      },
    );

    test(
      'then the explicitly declared "ivfflat" bit index with parameters exists with correct type and parameters.',
      () {
        var index = indexes.firstWhere(
          (idx) => idx.indexName == 'bit_index_ivfflat_with_params',
        );

        expect(index.type, 'ivfflat');
        expect(index.elements.length, 1);
        expect(index.elements.first.definition, 'bitIndexedIvfflatWithParams');
        expect(index.vectorDistanceFunction, VectorDistanceFunction.hamming);
        expect(index.parameters, {'lists': '300'});
      },
    );
  });

  group(
    'Given declared ObjectWithJsonb class when analyzing database schema',
    () {
      late List<IndexDefinition> indexes;

      setUpAll(() async {
        var databaseDefinition = await session.db.analyzer.analyze();

        var table = databaseDefinition.tables.firstWhere(
          (table) => table.name == 'object_with_jsonb',
        );

        indexes = table.indexes;
      });

      test(
        'then the explicitly declared gin index exists with default jsonb operator class.',
        () {
          final index = indexes.firstWhere(
            (idx) => idx.indexName == 'jsonb_index_gin',
          );

          expect(index.type, 'gin');
          expect(index.ginOperatorClass, GinOperatorClass.jsonbOps);
          expect(index.elements.length, 1);
          expect(index.elements.first.type, IndexElementDefinitionType.column);
          expect(index.elements.first.definition, 'jsonbIndexedGin');
        },
      );

      test(
        'then the explicitly declared gin index with operator class exists with correct operator class.',
        () {
          final index = indexes.firstWhere(
            (idx) => idx.indexName == 'jsonb_index_gin_with_operator_class',
          );

          expect(index.type, 'gin');
          expect(index.ginOperatorClass, GinOperatorClass.jsonbPathOps);
          expect(index.elements.length, 1);
          expect(index.elements.first.type, IndexElementDefinitionType.column);
          expect(
            index.elements.first.definition,
            'jsonbIndexedGinJsonbPath',
          );
        },
      );

      test(
        'then the implicit gin index exists with default type and operator class.',
        () {
          final index = indexes.firstWhere(
            (idx) => idx.indexName == 'jsonb_index_implicit_gin',
          );

          expect(index.type, 'gin');
          expect(index.ginOperatorClass, GinOperatorClass.jsonbOps);
          expect(index.elements.length, 1);
          expect(index.elements.first.type, IndexElementDefinitionType.column);
          expect(
            index.elements.first.definition,
            'jsonbIndexedImplicitGin',
          );
        },
      );
    },
  );

  group(
    'Given declared ObjectWithTrgm class when analyzing database schema',
    () {
      late List<IndexDefinition> indexes;

      setUpAll(() async {
        var databaseDefinition = await session.db.analyzer.analyze();

        var table = databaseDefinition.tables.firstWhere(
          (table) => table.name == 'object_with_trgm',
        );

        indexes = table.indexes;
      });

      test(
        'then the explicitly declared gin trigram index exists with trgm operator class.',
        () {
          final index = indexes.firstWhere(
            (idx) => idx.indexName == 'search_text_trgm_idx',
          );

          expect(index.type, 'gin');
          expect(index.ginOperatorClass, GinOperatorClass.trgmOps);
          expect(index.elements.length, 1);
          expect(index.elements.first.type, IndexElementDefinitionType.column);
          expect(index.elements.first.definition, 'searchTextIndexed');
        },
      );

      test(
        'then the nullable string gin trigram index exists with trgm operator class.',
        () {
          final index = indexes.firstWhere(
            (idx) => idx.indexName == 'nullable_search_text_trgm_idx',
          );

          expect(index.type, 'gin');
          expect(index.ginOperatorClass, GinOperatorClass.trgmOps);
          expect(index.elements.length, 1);
          expect(index.elements.first.type, IndexElementDefinitionType.column);
          expect(
            index.elements.first.definition,
            'nullableSearchTextIndexed',
          );
        },
      );
    },
  );

  group(
    'Given declared ObjectWithGeographyPoint class when analyzing database schema',
    () {
      late List<IndexDefinition> indexes;

      setUpAll(() async {
        var databaseDefinition = await session.db.analyzer.analyze();

        var table = databaseDefinition.tables.firstWhere(
          (table) => table.name == 'object_with_geography_point',
        );

        indexes = table.indexes;
      });

      test(
        'then the implicitly declared geography index exists with default type "gist".',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'geography_point_index_default',
          );

          expect(index.type, 'gist');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'point');
        },
      );

      test(
        'then the explicitly declared "gist" geography index exists with correct type.',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'geography_point_index_gist',
          );

          expect(index.type, 'gist');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'pointIndexedGist');
        },
      );

      test(
        'then the explicitly declared "spgist" geography index exists with correct type.',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'geography_point_index_spgist',
          );

          expect(index.type, 'spgist');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'pointIndexedSpgist');
        },
      );
    },
  );

  group(
    'Given declared ObjectWithGeographyLineString class when analyzing database schema',
    () {
      late List<IndexDefinition> indexes;

      setUpAll(() async {
        var databaseDefinition = await session.db.analyzer.analyze();

        var table = databaseDefinition.tables.firstWhere(
          (table) => table.name == 'object_with_geography_line_string',
        );

        indexes = table.indexes;
      });

      test(
        'then the implicitly declared geography index exists with default type "gist".',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'geography_line_string_index_default',
          );

          expect(index.type, 'gist');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'lineString');
        },
      );

      test(
        'then the explicitly declared "gist" geography index exists with correct type.',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'geography_line_string_index_gist',
          );

          expect(index.type, 'gist');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'lineStringIndexedGist');
        },
      );

      test(
        'then the explicitly declared "spgist" geography index exists with correct type.',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'geography_line_string_index_spgist',
          );

          expect(index.type, 'spgist');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'lineStringIndexedSpgist');
        },
      );
    },
  );

  group(
    'Given declared ObjectWithGeographyPolygon class when analyzing database schema',
    () {
      late List<IndexDefinition> indexes;

      setUpAll(() async {
        var databaseDefinition = await session.db.analyzer.analyze();

        var table = databaseDefinition.tables.firstWhere(
          (table) => table.name == 'object_with_geography_polygon',
        );

        indexes = table.indexes;
      });

      test(
        'then the implicitly declared geography index exists with default type "gist".',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'geography_polygon_index_default',
          );

          expect(index.type, 'gist');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'polygon');
        },
      );

      test(
        'then the explicitly declared "gist" geography index exists with correct type.',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'geography_polygon_index_gist',
          );

          expect(index.type, 'gist');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'polygonIndexedGist');
        },
      );

      test(
        'then the explicitly declared "spgist" geography index exists with correct type.',
        () {
          var index = indexes.firstWhere(
            (idx) => idx.indexName == 'geography_polygon_index_spgist',
          );

          expect(index.type, 'spgist');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'polygonIndexedSpgist');
        },
      );
    },
  );

  group(
    'Given declared ObjectWithGeographyGeometryCollection class when analyzing database schema',
    () {
      late List<IndexDefinition> indexes;

      setUpAll(() async {
        var databaseDefinition = await session.db.analyzer.analyze();

        var table = databaseDefinition.tables.firstWhere(
          (table) => table.name == 'object_with_geography_geometry_collection',
        );

        indexes = table.indexes;
      });

      test(
        'then the implicitly declared geography index exists with default type "gist".',
        () {
          var index = indexes.firstWhere(
            (idx) =>
                idx.indexName == 'geography_geometry_collection_index_default',
          );

          expect(index.type, 'gist');
          expect(index.elements.length, 1);
          expect(index.elements.first.definition, 'geometryCollection');
        },
      );

      test(
        'then the explicitly declared "gist" geography index exists with correct type.',
        () {
          var index = indexes.firstWhere(
            (idx) =>
                idx.indexName == 'geography_geometry_collection_index_gist',
          );

          expect(index.type, 'gist');
          expect(index.elements.length, 1);
          expect(
            index.elements.first.definition,
            'geometryCollectionIndexedGist',
          );
        },
      );

      test(
        'then the explicitly declared "spgist" geography index exists with correct type.',
        () {
          var index = indexes.firstWhere(
            (idx) =>
                idx.indexName == 'geography_geometry_collection_index_spgist',
          );

          expect(index.type, 'spgist');
          expect(index.elements.length, 1);
          expect(
            index.elements.first.definition,
            'geometryCollectionIndexedSpgist',
          );
        },
      );
    },
  );
}
