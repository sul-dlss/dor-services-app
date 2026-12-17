# frozen_string_literal: true

require 'rails_helper'
RSpec.describe Indexing::Indexers::RightsMetadataIndexer do
  subject(:doc) { indexer.to_solr }

  let(:license) { 'https://creativecommons.org/publicdomain/zero/1.0/legalcode' }
  let(:expected_text) do
    [
      'Copyright © World Trade Organization',
      'Official WTO documents are free for public use.'
    ]
  end
  let(:indexer) do
    described_class.new(cocina:)
  end

  context 'with a collection' do
    let(:access) { 'world' }

    let(:cocina) do
      build(:collection).new(
        access: {
          view: access,
          license:,
          copyright: 'Copyright © World Trade Organization',
          useAndReproductionStatement: 'Official WTO documents are free for public use.'
        }
      )
    end

    context 'with world access' do
      let(:access) { 'world' }

      it 'has the fields used by argo' do
        expect(doc).to include(
          'copyright_ssim' => 'Copyright © World Trade Organization',
          'use_statement_ssim' => 'Official WTO documents are free for public use.',
          'access_text_unstemmed_im' => expected_text,
          'access_tenim' => expected_text,
          'use_license_machine_ssidv' => 'CC0-1.0',
          'use_license_label_uri_ssidv' => 'CC0 1.0 Universal:https://creativecommons.org/publicdomain/zero/1.0/legalcode',
          'use_license_label_ss' => 'CC0 1.0 Universal',
          'use_license_uri_ssidv' => 'https://creativecommons.org/publicdomain/zero/1.0/legalcode',
          'rights_descriptions_ssimdv' => 'world'
        )
      end
    end

    context 'with dark access' do
      let(:access) { 'dark' }

      it 'has the fields used by argo' do
        expect(doc).to include(
          'copyright_ssim' => 'Copyright © World Trade Organization',
          'use_statement_ssim' => 'Official WTO documents are free for public use.',
          'access_text_unstemmed_im' => expected_text,
          'access_tenim' => expected_text,
          'use_license_machine_ssidv' => 'CC0-1.0',
          'use_license_label_uri_ssidv' => 'CC0 1.0 Universal:https://creativecommons.org/publicdomain/zero/1.0/legalcode',
          'use_license_label_ss' => 'CC0 1.0 Universal',
          'use_license_uri_ssidv' => 'https://creativecommons.org/publicdomain/zero/1.0/legalcode',
          'rights_descriptions_ssimdv' => 'dark'
        )
      end
    end
  end
  # rubocop:enable Style/StringHashKeys

  context 'with an item' do
    let(:cocina) do
      build(:dro).new(
        access:,
        structural:
      )
    end
    let(:structural) { {} }
    let(:access) do
      {
        view: 'world',
        download: 'world',
        license:,
        copyright: 'Copyright © World Trade Organization',
        useAndReproductionStatement: 'Official WTO documents are free for public use.'
      }
    end

    # rubocop:disable Style/StringHashKeys
    it 'has the fields used by argo' do
      expect(doc).to include(
        'copyright_ssim' => 'Copyright © World Trade Organization',
        'use_statement_ssim' => 'Official WTO documents are free for public use.',
        'access_text_unstemmed_im' => expected_text,
        'access_tenim' => expected_text,
        'use_license_machine_ssidv' => 'CC0-1.0',
        'use_license_label_uri_ssidv' => 'CC0 1.0 Universal:https://creativecommons.org/publicdomain/zero/1.0/legalcode',
        'use_license_label_ss' => 'CC0 1.0 Universal',
        'use_license_uri_ssidv' => 'https://creativecommons.org/publicdomain/zero/1.0/legalcode',
        'rights_descriptions_ssimdv' => ['world']
      )
    end

    describe 'access text search fields' do
      context 'with an embargo useAndReproductionStatement' do
        let(:access) do
          {
            view: 'world',
            download: 'none',
            copyright: 'Copyright © World Trade Organization',
            useAndReproductionStatement: 'Restricted until embargo lifted.',
            embargo: {
              releaseDate: '2024-06-06T07:00:00Z',
              view: 'world',
              download: 'world',
              useAndReproductionStatement: 'Free for public use after embargo.'
            }
          }
        end

        it 'indexes all access statements into search text fields' do
          expected = [
            'Copyright © World Trade Organization',
            'Restricted until embargo lifted.',
            'Free for public use after embargo.'
          ]
          expect(doc).to include(
            'use_statement_ssim' => 'Restricted until embargo lifted.',
            'access_text_unstemmed_im' => expected,
            'access_tenim' => expected
          )
        end
      end

      context 'when embargo useAndReproductionStatement matches access useAndReproductionStatement' do
        let(:access) do
          {
            view: 'world',
            download: 'none',
            copyright: 'Copyright © World Trade Organization',
            useAndReproductionStatement: 'Official WTO documents are free for public use.',
            embargo: {
              releaseDate: '2024-06-06T07:00:00Z',
              view: 'world',
              download: 'world',
              useAndReproductionStatement: 'Official WTO documents are free for public use.'
            }
          }
        end

        it 'deduplicates identical statements' do
          expect(doc).to include(
            'access_text_unstemmed_im' => expected_text,
            'access_tenim' => expected_text
          )
        end
      end

      context 'when only embargo useAndReproductionStatement is present' do
        let(:access) do
          {
            view: 'world',
            download: 'none',
            embargo: {
              releaseDate: '2024-06-06T07:00:00Z',
              view: 'world',
              download: 'world',
              useAndReproductionStatement: 'Free for public use after embargo.'
            }
          }
        end

        it 'indexes only the embargo statement into access search text fields' do
          expect(doc).to include(
            'access_text_unstemmed_im' => ['Free for public use after embargo.'],
            'access_tenim' => ['Free for public use after embargo.']
          )
          expect(doc).not_to have_key('copyright_ssim')
          expect(doc).not_to have_key('use_statement_ssim')
        end
      end

      context 'with blank or whitespace-only statements' do
        let(:access) do
          {
            view: 'world',
            download: 'none',
            copyright: '',
            useAndReproductionStatement: '   ',
            embargo: {
              releaseDate: '2024-06-06T07:00:00Z',
              view: 'world',
              download: 'world',
              useAndReproductionStatement: ''
            }
          }
        end

        it 'omits access search text fields' do
          expect(doc).not_to have_key('access_text_unstemmed_im')
          expect(doc).not_to have_key('access_tenim')
        end
      end

      context 'without copyright, useAndReproductionStatement, or embargo' do
        let(:access) do
          {
            view: 'world',
            download: 'world'
          }
        end

        it 'omits access search text fields' do
          expect(doc).not_to have_key('access_text_unstemmed_im')
          expect(doc).not_to have_key('access_tenim')
        end
      end

      context 'with descriptive access' do
        let(:cocina) do
          dro = build(:dro)
          dro.new(
            access:,
            description: dro.description.to_h.merge(
              access: { accessContact: [{ value: 'old-contact@example.com', type: 'email' }] },
              relatedResource: [
                { title: [{ value: 'Related' }], access: { physicalLocation: [{ value: 'Special Collections' }] } }
              ]
            )
          )
        end

        it 'indexes the descriptive access after the access statements' do
          expected = [*expected_text, 'old-contact@example.com', 'Special Collections']
          expect(doc).to include(
            'access_text_unstemmed_im' => expected,
            'access_tenim' => expected
          )
        end
      end

      context 'with descriptive access and no access statements' do
        let(:access) { { view: 'world', download: 'world' } }
        let(:cocina) do
          dro = build(:dro)
          dro.new(
            access:,
            description: dro.description.to_h.merge(
              access: { digitalRepository: [{ value: 'Stanford Digital Repository' }] }
            )
          )
        end

        it 'indexes only the descriptive access' do
          expect(doc).to include(
            'access_text_unstemmed_im' => ['Stanford Digital Repository'],
            'access_tenim' => ['Stanford Digital Repository']
          )
          expect(doc).not_to have_key('copyright_ssim')
        end
      end
    end

    describe 'license fields' do
      subject(:license_fields) do
        doc.slice('use_license_machine_ssidv', 'use_license_label_uri_ssidv', 'use_license_label_ss',
                  'use_license_uri_ssidv')
      end

      context 'with a Creative Commons license' do
        let(:license) { 'https://creativecommons.org/licenses/by-nc-nd/4.0/legalcode' }

        it do
          expect(license_fields).to eq(
            'use_license_machine_ssidv' => 'CC BY-NC-ND 4.0',
            'use_license_label_uri_ssidv' => 'CC BY-NC-ND 4.0 Attribution-NonCommercial-NoDerivatives International:' \
                                             'https://creativecommons.org/licenses/by-nc-nd/4.0/legalcode',
            'use_license_label_ss' => 'CC BY-NC-ND 4.0 Attribution-NonCommercial-NoDerivatives International',
            'use_license_uri_ssidv' => license
          )
        end
      end

      context 'with an open source license' do
        let(:license) { 'https://opensource.org/licenses/MIT' }

        it do
          expect(license_fields).to eq(
            'use_license_machine_ssidv' => 'MIT',
            'use_license_label_uri_ssidv' => 'MIT License:https://opensource.org/licenses/MIT',
            'use_license_label_ss' => 'MIT License',
            'use_license_uri_ssidv' => license
          )
        end
      end

      context 'with the legacy none license' do
        let(:license) { 'https://cocina.sul.stanford.edu/licenses/none' }

        it do
          expect(license_fields).to eq(
            'use_license_machine_ssidv' => 'none',
            'use_license_label_uri_ssidv' => 'None:https://cocina.sul.stanford.edu/licenses/none',
            'use_license_label_ss' => 'None',
            'use_license_uri_ssidv' => license
          )
        end
      end

      context 'with an unmapped license' do
        let(:license) { 'http://opendatacommons.org/licenses/odbl/1.0/' }

        it do
          expect(license_fields).to eq(
            'use_license_machine_ssidv' => license,
            'use_license_label_uri_ssidv' => "#{license}:#{license}",
            'use_license_label_ss' => license,
            'use_license_uri_ssidv' => license
          )
        end
      end

      context 'without a license' do
        let(:license) { nil }

        it { is_expected.to eq({}) }
      end
    end
    # rubocop:enable Style/StringHashKeys

    describe 'rights descriptions' do
      subject { doc['rights_descriptions_ssimdv'] }

      let(:structural) do
        {
          contains: [
            {
              type: Cocina::Models::FileSetType.page,
              externalIdentifier: 'https://cocina.sul.stanford.edu/fileSet/d906da21-aca1-4b95-b7d1-c14c23cd93e6',
              label: 'Page 1',
              version: 5,
              structural: {
                contains: [
                  {
                    type: Cocina::Models::ObjectType.file,
                    externalIdentifier: 'https://cocina.sul.stanford.edu/file/4d88213d-f150-45ae-a58a-08b1045db2a0',
                    label: '50807230_0001.jp2',
                    filename: '50807230_0001.jp2',
                    size: 3_575_822,
                    version: 5,
                    hasMimeType: 'image/jp2',
                    hasMessageDigests: [
                      {
                        type: 'sha1',
                        digest: '0a089200032d209e9b3e7f7768dd35323a863fcc'
                      },
                      {
                        type: 'md5',
                        digest: 'c99fae3c4c53e40824e710440f08acb9'
                      }
                    ],
                    access: file_access,
                    administrative: {
                      publish: false,
                      sdrPreserve: false,
                      shelve: false
                    },
                    presentation: {}
                  }
                ]
              }
            }
          ]
        }
      end

      context 'when citation only' do
        let(:access) do
          {
            view: 'citation-only',
            download: 'none'
          }
        end

        let(:file_access) do
          {
            view: 'dark',
            download: 'none'
          }
        end

        it { is_expected.to eq ['citation'] }
      end

      context 'when controlled digital lending' do
        let(:access) do
          {
            view: 'stanford',
            download: 'none',
            controlledDigitalLending: true
          }
        end

        let(:file_access) do
          {
            view: 'stanford',
            download: 'none',
            controlledDigitalLending: false
          }
        end

        it { is_expected.to eq 'controlled digital lending' }
      end

      context 'when dark' do
        let(:access) do
          {
            view: 'dark',
            download: 'none'
          }
        end

        let(:file_access) do
          {
            view: 'dark',
            download: 'none'
          }
        end

        it { is_expected.to eq ['dark'] }
      end

      context 'when location' do
        context 'when downloadable' do
          let(:access) do
            {
              view: 'location-based',
              download: 'location-based',
              location: 'spec'
            }
          end

          let(:file_access) do
            {
              view: 'location-based',
              download: 'location-based',
              location: 'spec'
            }
          end

          it { is_expected.to eq ['location: spec'] }
        end

        context 'when not downloadable' do
          let(:access) do
            {
              view: 'location-based',
              download: 'none',
              location: 'spec'
            }
          end

          let(:file_access) do
            {
              view: 'location-based',
              download: 'none',
              location: 'spec'
            }
          end

          it { is_expected.to eq ['location: spec (no-download)'] }
        end
      end

      context 'when world readable and location download' do
        let(:access) do
          {
            view: 'world',
            download: 'location-based',
            location: 'spec'
          }
        end

        let(:file_access) do
          {
            view: 'world',
            download: 'location-based',
            location: 'spec'
          }
        end

        it { is_expected.to eq ['world (no-download)', 'location: spec'] }
      end

      context 'when stanford readable and location download' do
        let(:access) do
          {
            view: 'stanford',
            download: 'location-based',
            location: 'spec'
          }
        end

        let(:file_access) do
          {
            view: 'stanford',
            download: 'location-based',
            location: 'spec'
          }
        end

        it { is_expected.to eq ['stanford (no-download)', 'location: spec'] }
      end

      context 'when world readable and no-download' do
        let(:access) do
          {
            view: 'world',
            download: 'none'
          }
        end

        let(:file_access) do
          {
            view: 'world',
            download: 'none'
          }
        end

        it { is_expected.to eq ['world (no-download)'] }
      end

      context 'when stanford readable and no-download' do
        let(:access) do
          {
            view: 'stanford',
            download: 'none',
            controlledDigitalLending: false
          }
        end

        let(:file_access) do
          {
            view: 'stanford',
            download: 'none',
            controlledDigitalLending: false
          }
        end

        it { is_expected.to eq ['stanford (no-download)'] }
      end

      context 'when stanford, dark (file)' do
        # via https://argo.stanford.edu/view/druid:hz651dj0129
        let(:access) do
          {
            view: 'stanford',
            download: 'stanford'
          }
        end

        let(:file_access) do
          {
            view: 'dark',
            download: 'none'
          }
        end

        it { is_expected.to eq ['stanford', 'dark (file)'] }
      end

      context 'when stanford, world (file)' do
        # Via https://argo.stanford.edu/view/druid:bb142ws0723
        let(:structural) do
          {
            contains: [
              {
                type: Cocina::Models::FileSetType.page,
                externalIdentifier: 'https://cocina.sul.stanford.edu/fileSet/d906da21-aca1-4b95-b7d1-c14c23cd93e6',
                label: 'Page 1',
                version: 5,
                structural: {
                  contains: [
                    {
                      type: Cocina::Models::ObjectType.file,
                      externalIdentifier: 'https://cocina.sul.stanford.edu/file/4d88213d-f150-45ae-a58a-08b1045db2a0',
                      label: '50807230_0001.jp2',
                      filename: '50807230_0001.jp2',
                      size: 3_575_822,
                      version: 5,
                      hasMimeType: 'image/jp2',
                      hasMessageDigests: [
                        {
                          type: 'sha1',
                          digest: '0a089200032d209e9b3e7f7768dd35323a863fcc'
                        },
                        {
                          type: 'md5',
                          digest: 'c99fae3c4c53e40824e710440f08acb9'
                        }
                      ],
                      access: file_access,
                      administrative: {
                        publish: false,
                        sdrPreserve: false,
                        shelve: false
                      },
                      presentation: {}
                    }
                  ]
                }
              }
            ]
          }
        end
        let(:access) do
          {
            view: 'stanford',
            download: 'stanford'
          }
        end

        let(:file_access) do
          {
            view: 'world',
            download: 'world'
          }
        end

        it { is_expected.to eq ['stanford', 'world (file)'] }
      end

      context 'when citation, world (file)' do
        # https://argo.stanford.edu/view/druid:mq506jn2183
        let(:structural) do
          {
            contains: [
              {
                type: Cocina::Models::FileSetType.page,
                externalIdentifier: 'https://cocina.sul.stanford.edu/fileSet/d906da21-aca1-4b95-b7d1-c14c23cd93e6',
                label: 'Page 1',
                version: 5,
                structural: {
                  contains: [
                    {
                      type: Cocina::Models::ObjectType.file,
                      externalIdentifier: 'https://cocina.sul.stanford.edu/file/4d88213d-f150-45ae-a58a-08b1045db2a0',
                      label: '50807230_0001.jp2',
                      filename: '50807230_0001.jp2',
                      size: 3_575_822,
                      version: 5,
                      hasMimeType: 'image/jp2',
                      hasMessageDigests: [
                        {
                          type: 'sha1',
                          digest: '0a089200032d209e9b3e7f7768dd35323a863fcc'
                        },
                        {
                          type: 'md5',
                          digest: 'c99fae3c4c53e40824e710440f08acb9'
                        }
                      ],
                      access: file_access,
                      administrative: {
                        publish: false,
                        sdrPreserve: false,
                        shelve: false
                      },
                      presentation: {}
                    }
                  ]
                }
              }
            ]
          }
        end

        let(:access) do
          {
            view: 'citation-only',
            download: 'none'
          }
        end

        let(:file_access) do
          {
            view: 'world',
            download: 'world'
          }
        end

        it { is_expected.to eq ['citation', 'world (file)'] }
      end

      context 'when world (no-download), stanford (no-download) (file)' do
        # via https://argo.stanford.edu/view/druid:cb810hh5010
        let(:structural) do
          {
            contains: [
              {
                type: Cocina::Models::FileSetType.page,
                externalIdentifier: 'https://cocina.sul.stanford.edu/fileSet/d906da21-aca1-4b95-b7d1-c14c23cd93e6',
                label: 'Page 1',
                version: 5,
                structural: {
                  contains: [
                    {
                      type: Cocina::Models::ObjectType.file,
                      externalIdentifier: 'https://cocina.sul.stanford.edu/file/4d88213d-f150-45ae-a58a-08b1045db2a0',
                      label: '50807230_0001.jp2',
                      filename: '50807230_0001.jp2',
                      size: 3_575_822,
                      version: 5,
                      hasMimeType: 'image/jp2',
                      hasMessageDigests: [
                        {
                          type: 'sha1',
                          digest: '0a089200032d209e9b3e7f7768dd35323a863fcc'
                        },
                        {
                          type: 'md5',
                          digest: 'c99fae3c4c53e40824e710440f08acb9'
                        }
                      ],
                      access: file_access,
                      administrative: {
                        publish: false,
                        sdrPreserve: false,
                        shelve: false
                      },
                      presentation: {}
                    }
                  ]
                }
              }
            ]
          }
        end
        let(:access) do
          {
            view: 'world',
            download: 'none'
          }
        end

        let(:file_access) do
          {
            view: 'stanford',
            download: 'none',
            controlledDigitalLending: false
          }
        end

        it { is_expected.to eq ['world (no-download)', 'stanford (no-download) (file)'] }
      end

      context 'when two object level access. stanford, world (no-download), and world (file)' do
        # via https://argo.stanford.edu/view/druid:bd336ff4952
        let(:structural) do
          {
            contains: [
              {
                type: Cocina::Models::FileSetType.page,
                externalIdentifier: 'https://cocina.sul.stanford.edu/fileSet/d906da21-aca1-4b95-b7d1-c14c23cd93e6',
                label: 'Page 1',
                version: 5,
                structural: {
                  contains: [
                    {
                      type: Cocina::Models::ObjectType.file,
                      externalIdentifier: 'https://cocina.sul.stanford.edu/file/4d88213d-f150-45ae-a58a-08b1045db2a0',
                      label: '50807230_0001.jp2',
                      filename: '50807230_0001.jp2',
                      size: 3_575_822,
                      version: 5,
                      hasMimeType: 'image/jp2',
                      hasMessageDigests: [
                        {
                          type: 'sha1',
                          digest: '0a089200032d209e9b3e7f7768dd35323a863fcc'
                        },
                        {
                          type: 'md5',
                          digest: 'c99fae3c4c53e40824e710440f08acb9'
                        }
                      ],
                      access: file_access,
                      administrative: {
                        publish: false,
                        sdrPreserve: false,
                        shelve: false
                      },
                      presentation: {}
                    }
                  ]
                }
              }
            ]
          }
        end
        let(:access) do
          {
            view: 'world',
            download: 'stanford'
          }
        end

        let(:file_access) do
          {
            view: 'world',
            download: 'world'
          }
        end

        it { is_expected.to eq ['stanford', 'world (no-download)', 'world (file)'] }
      end

      context 'when file level access has a read location' do
        let(:access) do
          {
            view: 'citation-only',
            download: 'none'
          }
        end

        let(:file_access) do
          {
            view: 'location-based',
            download: 'none',
            location: 'm&m'
          }
        end

        it { is_expected.to eq ['citation', 'location: m&m (no-download) (file)'] }
      end

      context 'when file level access has stanford and a download location' do
        let(:access) do
          {
            view: 'citation-only',
            download: 'none'
          }
        end

        let(:file_access) do
          {
            view: 'stanford',
            download: 'location-based',
            location: 'm&m'
          }
        end

        it { is_expected.to eq ['citation', 'stanford (no-download) (file)', 'location: m&m (file)'] }
      end

      context 'when file level access has world and a download location' do
        let(:access) do
          {
            view: 'citation-only',
            download: 'none'
          }
        end

        let(:file_access) do
          {
            view: 'world',
            download: 'location-based',
            location: 'm&m'
          }
        end

        it { is_expected.to eq ['citation', 'world (no-download) (file)', 'location: m&m (file)'] }
      end

      context 'when file level access has world and stanford download' do
        let(:access) do
          {
            view: 'citation-only',
            download: 'none'
          }
        end

        let(:file_access) do
          {
            view: 'world',
            download: 'stanford'
          }
        end

        it { is_expected.to eq ['citation', 'world (no-download) (file)', 'stanford (file)'] }
      end
    end
  end
end
