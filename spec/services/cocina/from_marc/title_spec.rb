# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Cocina::FromMarc::Title do
  describe '.build' do
    subject(:build) do
      described_class.build(marc:, notifier:)
    end

    let(:notifier) { instance_double(Cocina::Models::Mapping::ErrorNotifier) }
    let(:marc) { MARC::Record.new_from_hash(marc_hash) }

    context 'with no title fields' do
      let(:marc_hash) do
        {
          'fields' => [
            { 'xxx' => { 'subfields' => [{ 'a' => 'nothing' }] } }
          ]
        }
      end

      before do
        allow(notifier).to receive(:error)
        allow(notifier).to receive(:warn)
      end

      it 'returns empty and notifies error' do
        expect(build).to be_nil
        expect(notifier).to have_received(:error).with('Missing title')
      end
    end

    context 'with a 245a and no non-sorting (ind2)' do
      let(:marc_hash) do
        {
          'fields' => [
            { '245' => { 'ind1' => '1', 'ind2' => '0',
                         'subfields' => [{ 'a' => 'Gaudy night /' }, { 'c' => 'by Dorothy L. Sayers' }] } }
          ]
        }
      end

      it 'returns the title' do
        expect(build).to eq([{ value: 'Gaudy night' }])
      end
    end

    context 'with a 245a and non-sorting (ind2) and no 880' do
      let(:marc_hash) do
        {
          'fields' => [
            { '245' => { 'ind1' => '1', 'ind2' => '4',
                         'subfields' => [{ 'a' => 'The unpleasantness at the Bellona Club.' }] } }
          ]
        }
      end

      it 'returns the title' do
        expect(build).to eq([
                              {
                                structuredValue: [
                                  { value: 'The', type: 'nonsorting characters' },
                                  { value: 'unpleasantness at the Bellona Club.', type: 'main title' }
                                ]
                              }
                            ])
      end
    end

    context 'with non-sorting characters that are punctuation (ind2)' do
      # See mb127bq5886
      let(:marc_hash) do
        {
          'fields' => [
            { '245' => { 'ind1' => '1', 'ind2' => '1',
                         'subfields' => [{ 'a' => '[Photographs of the Stanford campus]' }] } }
          ]
        }
      end

      it 'retains the punctuation in the non-sorting characters' do
        expect(build).to eq([
                              {
                                structuredValue: [
                                  { value: '[', type: 'nonsorting characters' },
                                  { value: 'Photographs of the Stanford campus]', type: 'main title' }
                                ]
                              }
                            ])
      end
    end

    context 'with non-sorting characters ending in an apostrophe (ind2)' do
      let(:marc_hash) do
        {
          'fields' => [
            { '245' => { 'ind1' => '1', 'ind2' => '2',
                         'subfields' => [{ 'a' => "L'étranger /" }, { 'c' => 'Albert Camus.' }] } }
          ]
        }
      end

      it 'retains the apostrophe in the non-sorting characters' do
        expect(build).to eq([
                              {
                                structuredValue: [
                                  { value: "L'", type: 'nonsorting characters' },
                                  { value: 'étranger', type: 'main title' }
                                ]
                              }
                            ])
      end
    end

    context 'with non-sorting characters ending in a hyphen (ind2)' do
      let(:marc_hash) do
        {
          'fields' => [
            { '245' => { 'ind1' => '1', 'ind2' => '3',
                         'subfields' => [{ 'a' => 'al-Kitāb.' }] } }
          ]
        }
      end

      it 'retains the hyphen in the non-sorting characters' do
        expect(build).to eq([
                              {
                                structuredValue: [
                                  { value: 'al-', type: 'nonsorting characters' },
                                  { value: 'Kitāb.', type: 'main title' }
                                ]
                              }
                            ])
      end
    end

    context 'with a 245a and empty non-sorting (ind2)' do
      let(:marc_hash) do
        {
          'fields' => [
            { '245' => { 'ind1' => ' ', 'ind2' => ' ',
                         'subfields' => [{ 'a' => 'Gaudy night /' }, { 'c' => 'by Dorothy L. Sayers' }] } }
          ]
        }
      end

      it 'returns the title' do
        expect(build).to eq([{ value: 'Gaudy night' }])
      end
    end

    context 'with a 245a and an empty subfield b' do
      # See az543gm6497
      let(:marc_hash) do
        {
          'fields' => [
            { '245' => { 'ind1' => '1', 'ind2' => '0', 'subfields' => [
              { 'a' => 'Cameroons under United Kingdom trusteeship, 1948 :' },
              { 'b' => '/' },
              { 'c' => 'drawn and reproduced by Survey Department, Lagos, Nigeria.' }
            ] } }
          ]
        }
      end

      it 'returns the basic title, ignoring the empty subfield b' do
        expect(build).to eq([{ value: 'Cameroons under United Kingdom trusteeship, 1948' }])
      end
    end

    context 'with title with subtitle (245 abfgknps)' do
      let(:marc_hash) do
        {
          'fields' => [
            { '245' => { 'ind1' => '1', 'ind2' => '4', 'subfields' => [
              { 'a' => 'The medium term expenditure framework (MTEF) for ... and the annual estimates for ...' },
              { 'n' => '016,' },
              { 'p' => 'Ministry of Tourism :' },
              { 'b' => 'expenditure to be met out of moneys granted and drawn from the consolidated fund, central government budget.' }
            ] } }
          ]
        }
      end

      it 'returns the title with structured value' do
        expect(build).to eq([
                              {
                                structuredValue: [
                                  { value: 'The', type: 'nonsorting characters' },
                                  {
                                    value: 'medium term expenditure framework (MTEF) for ... and the annual estimates for ...', type: 'main title'
                                  },
                                  {
                                    value: '016, Ministry of Tourism : expenditure to be met out of moneys granted and drawn from the consolidated fund, central government budget.', type: 'subtitle'
                                  }
                                ]
                              }
                            ])
      end
    end

    context 'with title with multiple parts (245 abfgknps)' do
      let(:marc_hash) do
        {
          'fields' => [
            { '245' => { 'ind1' => '1', 'ind2' => '0', 'subfields' => [
              { 'a' => 'Main title :' },
              { 'b' => 'subtitle,' },
              { 'f' => 'inclusive dates,' },
              { 'g' => 'bulk dates,' },
              { 'k' => 'form,' },
              { 'n' => 'part name,' },
              { 'p' => 'part number,' },
              { 's' => 'version.' }
            ] } }
          ]
        }
      end

      it 'returns the title with structured value' do
        expect(build).to eq([
                              {
                                structuredValue: [
                                  { value: 'Main title', type: 'main title' },
                                  {
                                    value: 'subtitle, inclusive dates, bulk dates, form, part name, part number, version.', type: 'subtitle'
                                  }
                                ]
                              }
                            ])
      end
    end

    context 'with title with multiple scripts and multiple parts (245/880)' do
      let(:marc_hash) do
        {
          'fields' => [
            { '245' => { 'ind1' => '1', 'ind2' => '0', 'subfields' => [
              { '6' => '880-01' },
              { 'a' => 'Publichnai͡a zhenshchina ili publichnai͡a lichnostʹ? :' },
              { 'b' => 'zhenskie obrazy v kino /' },
              { 'c' => 'S.A. Smagina.' }
            ] } },
            { '880' => { 'ind1' => '1', 'ind2' => '0', 'subfields' => [
              { '6' => '245-01' },
              { 'a' => 'Публичная женщина или публичная личность:' },
              { 'b' => 'женские образы в кино /' },
              { 'c' => 'С.А. Смагина.' }
            ] } }
          ]
        }
      end

      it 'returns the title with parallel values' do
        expect(build).to eq([
                              {
                                parallelValue: [
                                  {
                                    structuredValue: [
                                      { value: 'Publichnai͡a zhenshchina ili publichnai͡a lichnostʹ?',
                                        type: 'main title' },
                                      { value: 'zhenskie obrazy v kino', type: 'subtitle' }
                                    ]
                                  },
                                  {
                                    structuredValue: [
                                      { value: 'Публичная женщина или публичная личность', type: 'main title' },
                                      { value: 'женские образы в кино', type: 'subtitle' }
                                    ]
                                  }
                                ]
                              }
                            ])
      end
    end

    context 'with title with multiple scripts and single parts (245/880)' do
      # See a10574536
      let(:marc_hash) do
        {
          'fields' => [
            { '245' => { 'ind1' => '1', 'ind2' => '0', 'subfields' => [
              { '6' => '880-02' },
              { 'a' => 'Mas̲navī.' }
            ] } },
            { '880' => { 'ind1' => '1', 'ind2' => '0', 'subfields' => [
              { '6' => '245-02//r' },
              { 'a' => 'مثنوى.' }
            ] } }
          ]
        }
      end

      it 'returns the title with parallel values' do
        expect(build).to eq([
                              {
                                parallelValue: [
                                  { value: 'Mas̲navī.' },
                                  { value: 'مثنوى.' }
                                ]
                              }
                            ])
      end
    end

    context 'with title with multiple scripts and non-sorting characters (245/880)' do
      # See yt945wz5602
      let(:marc_hash) do
        {
          'fields' => [
            { '245' => { 'ind1' => '1', 'ind2' => '3', 'subfields' => [
              { '6' => '880-02' },
              { 'a' => 'ha-Ṿeʻidah ha-shelishit shel ha-Mizraḥi :' },
              { 'b' => 'Shiḳago, 23, 25, 26, ṿe-27 Iyar, din ṿe-ḥeshbon rishmi.' }
            ] } },
            { '880' => { 'ind1' => '1', 'ind2' => '1', 'subfields' => [
              { '6' => '245-02//r' },
              { 'a' => 'הועידה השלישית של המזרחי :' },
              { 'b' => 'שיקגו, כ"ג, כ"ה, כ"ו וכ"ז אייר, דין וחשבון רשמי.' }
            ] } }
          ]
        }
      end

      it 'does not split non-sorting characters out of the main title' do
        expect(build).to eq([
                              {
                                parallelValue: [
                                  {
                                    structuredValue: [
                                      { value: 'ha-Ṿeʻidah ha-shelishit shel ha-Mizraḥi', type: 'main title' },
                                      { value: 'Shiḳago, 23, 25, 26, ṿe-27 Iyar, din ṿe-ḥeshbon rishmi.',
                                        type: 'subtitle' }
                                    ]
                                  },
                                  {
                                    structuredValue: [
                                      { value: 'הועידה השלישית של המזרחי', type: 'main title' },
                                      { value: 'שיקגו, כ"ג, כ"ה, כ"ו וכ"ז אייר, דין וחשבון רשמי.', type: 'subtitle' }
                                    ]
                                  }
                                ]
                              }
                            ])
      end
    end

    context 'when title and alternative both have multiple scripts (245, 246, 880s for each)' do
      # See a11349573
      let(:marc_hash) do
        {
          'fields' => [
            { '245' => { 'ind1' => '1', 'ind2' => '0', 'subfields' => [{ '6' => '880-01' }, { 'a' => 'Ichimanbun no ichi chikeizu Fuzan' }] } },
            { '246' => { 'ind1' => '1', 'ind2' => ' ', 'subfields' => [{ '6' => '880-04' }, { 'a' => 'Fuzan' }] } },
            { '880' => { 'ind1' => '1', 'ind2' => '0', 'subfields' => [{ '6' => '245-01' }, { 'a' => '一萬分一地形圖釜山' }] } },
            { '880' => { 'ind1' => '1', 'ind2' => ' ', 'subfields' => [{ '6' => '246-04' }, { 'a' => '釜山' }] } }
          ]
        }
      end

      it 'returns the main title as parallel basic values and the alternative as basic values' do
        expect(build).to eq([
                              {
                                parallelValue: [
                                  { value: 'Ichimanbun no ichi chikeizu Fuzan' },
                                  { value: '一萬分一地形圖釜山' }
                                ]
                              },
                              { value: 'Fuzan', type: 'alternative' },
                              { value: '釜山', type: 'alternative' }
                            ])
      end
    end

    context 'with title and alternative title (130, 245, and 246)' do
      # See 7769901
      let(:marc_hash) do
        {
          'fields' => [
            { '130' => { 'ind1' => '0', 'ind2' => ' ', 'subfields' => [
              { 'a' => 'Bible.' },
              { 'l' => 'English' },
              { 's' => 'Thomson.' },
              { 'f' => '1808.' }
            ] } },
            { '245' => { 'ind1' => '1', 'ind2' => '4', 'subfields' => [
              { 'a' => 'The Holy Bible,' },
              { 'b' => 'containing the Old and New Covenant, commonly called the Old and New Testament.' },
              { 'c' => 'Translated from the Greek by Charles Thomson.' }
            ] } },
            { '246' => { 'ind1' => '1', 'ind2' => '8', 'subfields' => [
              { 'a' => "Thomson's Bible" }
            ] } }
          ]
        }
      end

      it 'returns the title with parallel values' do
        expect(build).to eq([{
                              structuredValue: [
                                {
                                  value: 'The',
                                  type: 'nonsorting characters'
                                },
                                {
                                  value: 'Holy Bible',
                                  type: 'main title'
                                },
                                {
                                  value: 'containing the Old and New Covenant, commonly called the Old and New Testament.',
                                  type: 'subtitle'
                                }
                              ]
                            },
                             {
                               value: 'Bible. English Thomson. 1808.',
                               type: 'uniform'
                             },
                             {
                               value: "Thomson's Bible",
                               type: 'alternative'
                             }])
      end
    end

    context 'with alternative title with display label (246$i)' do
      let(:marc_hash) do
        {
          'fields' => [
            { '246' => { 'ind1' => '1', 'ind2' => ' ', 'subfields' => [
              { 'i' => 'Title should read:' },
              { 'a' => 'Valses nobles et sentimentales :' },
              { 'b' => 'danses,' },
              { 'f' => '1905,' },
              { 'g' => 'manuscripts,' },
              { 'n' => 'op. 5,' },
              { 'p' => 'L\'oiseau.' }
            ] } }
          ]
        }
      end

      it 'returns the alternative title with display label' do
        expect(build).to eq([
                              {
                                value: 'Valses nobles et sentimentales : danses, 1905, manuscripts, op. 5, L\'oiseau.',
                                displayLabel: 'Title should read:',
                                type: 'alternative'
                              }
                            ])
      end

      context 'with an alternate script (880)' do
        # see a10083790
        let(:marc_hash) do
          {
            'fields' => [
              { '246' => { 'ind1' => '3', 'ind2' => ' ',
                           'subfields' => [
                             { '6' => '880-03' },
                             { 'i' => 'At head of title on container:' },
                             { 'a' => 'Konghun paeu' }
                           ] } },
              { '880' => { 'ind1' => '3', 'ind2' => ' ',
                           'subfields' => [
                             { '6' => '246-03' },
                             { 'i' => 'At head of title on container:' },
                             { 'a' => '공훈 배우' }
                           ] } }
            ]
          }
        end

        it 'returns the alternative title with display label' do
          expect(build).to eq [
            {
              value: 'Konghun paeu',
              displayLabel: 'At head of title on container:',
              type: 'alternative'
            },
            {
              value: '공훈 배우',
              displayLabel: 'At head of title on container:',
              type: 'alternative'
            }
          ]
        end
      end
    end

    context 'with multiple alternative titles' do
      # see 10103299
      let(:marc_hash) do
        {
          'fields' => [
            { '246' => { 'ind1' => '3', 'ind2' => ' ',
                         'subfields' => [
                           { 'a' => 'California, Nevada, Texaco road map' }
                         ] } },
            { '246' => { 'ind1' => '3', 'ind2' => ' ',
                         'subfields' => [
                           { 'a' => 'Nevada' }
                         ] } },
            { '246' => { 'ind1' => '3', 'ind2' => ' ',
                         'subfields' => [
                           { 'a' => 'Texaco road map, western United States' }
                         ] } }
          ]
        }
      end

      it 'returns the alternative titles' do
        expect(build).to eq([
                              {
                                value: 'California, Nevada, Texaco road map',
                                type: 'alternative'
                              },
                              {
                                value: 'Nevada',
                                type: 'alternative'
                              },
                              {
                                value: 'Texaco road map, western United States',
                                type: 'alternative'
                              }
                            ])
      end
    end

    context 'with uniform title (240)' do
      let(:marc_hash) do
        {
          'fields' => [
            { '240' => { 'ind1' => '1', 'ind2' => '0', 'subfields' => [
              { 'a' => 'Beowulf.' },
              { 'l' => 'English' }
            ] } }
          ]
        }
      end

      it 'returns the uniform title' do
        expect(build).to eq([
                              { value: 'Beowulf. English', type: 'uniform' }
                            ])
      end
    end

    context 'with uniform title with all subfields (240)' do
      let(:marc_hash) do
        {
          'fields' => [
            { '240' => { 'ind1' => '1', 'ind2' => '0', 'subfields' => [
              { 'a' => 'Uniform title.' },
              { 'd' => 'Date of treaty,' },
              { 'f' => 'date of a work,' },
              { 'g' => 'misc info,' },
              { 'k' => 'form,' },
              { 'l' => 'language,' },
              { 'm' => 'medium of performance,' },
              { 'n' => 'part number,' },
              { 'o' => 'arranged music,' },
              { 'p' => 'part name,' },
              { 'r' => 'music key,' },
              { 's' => 'version.' }
            ] } }
          ]
        }
      end

      it 'returns the uniform title with all parts' do
        expect(build).to eq([
                              {
                                value: 'Uniform title. Date of treaty, date of a work, misc info, form, language, medium of performance, part number, arranged music, part name, music key, version.',
                                type: 'uniform'
                              }
                            ])
      end
    end

    context 'with uniform title (130)' do
      let(:marc_hash) do
        {
          'fields' => [
            { '130' => { 'ind1' => '0', 'ind2' => ' ', 'subfields' => [
              { 'a' => 'Bible.' },
              { 'l' => 'Kituba (Congo (Democratic Republic)).' },
              { 'f' => '1990.' },
              { '0' => '(SIRSI)4061207' }
            ] } }
          ]
        }
      end

      it 'returns the uniform title' do
        expect(build).to eq([
                              { value: 'Bible. Kituba (Congo (Democratic Republic)). 1990.', type: 'uniform' }
                            ])
      end
    end

    context 'with uniform title with all subfields (130)' do
      let(:marc_hash) do
        {
          'fields' => [
            { '130' => { 'ind1' => '0', 'ind2' => ' ', 'subfields' => [
              { 'a' => 'Uniform title.' },
              { 'd' => 'Date of treaty,' },
              { 'f' => 'date of a work,' },
              { 'g' => 'misc info,' },
              { 'k' => 'form,' },
              { 'l' => 'language,' },
              { 'm' => 'medium of performance,' },
              { 'n' => 'part number,' },
              { 'o' => 'arranged music,' },
              { 'p' => 'part name,' },
              { 'r' => 'music key,' },
              { 's' => 'version,' },
              { 't' => 'title.' }
            ] } }
          ]
        }
      end

      it 'returns the uniform title with all parts' do
        expect(build).to eq([
                              {
                                value: 'Uniform title. Date of treaty, date of a work, misc info, form, language, medium of performance, part number, arranged music, part name, music key, version, title.',
                                type: 'uniform'
                              }
                            ])
      end
    end

    context 'with a uniform title (730 ind2 != 2)' do
      let(:marc_hash) do
        {
          'fields' => [
            { '245' => { 'ind1' => '0', 'ind2' => '0', 'subfields' => [
              { 'a' => 'Must have a main title' }
            ] } },
            { '730' => { 'ind1' => '0', 'ind2' => ' ', 'subfields' => [
              { 'a' => 'Drehorgel.' }
            ] } }
          ]
        }
      end

      it 'returns the uniform title' do
        expect(build).to eq([
                              { value: 'Must have a main title' },
                              { value: 'Drehorgel.', type: 'uniform' }
                            ])
      end

      context 'with an 880' do
        # See a6722879
        let(:marc_hash) do
          {
            'fields' => [
              { '245' => { 'ind1' => '0', 'ind2' => '0', 'subfields' => [
                { 'a' => 'Must have a main title' }
              ] } },
              { '730' => { 'ind1' => '0', 'ind2' => ' ', 'subfields' => [
                { '6' => '880-05' },
                { 'a' => 'Ren min ri bao.' }
              ] } },
              { '880' => { 'ind1' => '0', 'ind2' => '0', 'subfields' => [
                { '6' => '730-05' },
                { 'a' => '人民日報.' }
              ] } }
            ]
          }
        end

        it 'returns the uniform title from the 880' do
          expect(build).to eq([
                                { value: 'Must have a main title' },
                                { value: 'Ren min ri bao.', type: 'uniform' },
                                { value: '人民日報.', type: 'uniform' }
                              ])
        end
      end
    end

    context 'with alternative title (740 ind2 blank)' do
      let(:marc_hash) do
        {
          'fields' => [
            { '740' => { 'ind1' => '4', 'ind2' => ' ', 'subfields' => [
              { 'a' => 'The five red herrings.' },
              { 'p' => 'Prologue,' },
              { 'n' => 'chapter 1.' }
            ] } }
          ]
        }
      end

      it 'returns the alternative title' do
        expect(build).to eq([
                              { value: 'The five red herrings. Prologue, chapter 1.', type: 'alternative' }
                            ])
      end
    end

    context 'with parallel structured title and a 740 alternative title (245/740/880)' do
      # See ha101tb7807
      let(:marc_hash) do
        {
          'fields' => [
            { '245' => { 'ind1' => '1', 'ind2' => '3', 'subfields' => [
              { '6' => '880-02' },
              { 'a' => 'ha-Tsiyonut ha-sotsiyalisṭit-- mahi =' },
              { 'b' => 'Was ist sozialistischer Zionismus /' },
              { 'c' => 'Berl Locker.' }
            ] } },
            { '740' => { 'ind1' => ' ', 'ind2' => '0', 'subfields' => [
              { 'a' => 'Was ist sozialistischer Zionismus.' }
            ] } },
            { '880' => { 'ind1' => '1', 'ind2' => '1', 'subfields' => [
              { '6' => '245-02//r' },
              { 'a' => 'הציונות הסוציאליסטית־מהי.' }
            ] } }
          ]
        }
      end

      it 'returns the parallel structured title and the alternative title' do
        expect(build).to eq([
                              {
                                parallelValue: [
                                  {
                                    structuredValue: [
                                      { value: 'ha-Tsiyonut ha-sotsiyalisṭit-- mahi =', type: 'main title' },
                                      { value: 'Was ist sozialistischer Zionismus', type: 'subtitle' }
                                    ]
                                  },
                                  { value: 'הציונות הסוציאליסטית־מהי.' }
                                ]
                              },
                              { value: 'Was ist sozialistischer Zionismus.', type: 'alternative' }
                            ])
      end
    end

    context 'with alternative title with multiple scripts (246/880)' do
      let(:marc_hash) do
        {
          'fields' => [
            { '246' => { 'ind1' => '3', 'ind2' => '0', 'subfields' => [
              { '6' => '880-02' },
              { 'a' => 'Nat͡sionalʹnye i mezhdunarodnye proekty razvitii͡a na evraziĭskom prostranstve i perspektivy ikh sopri͡azhenii͡a' }
            ] } },
            { '880' => { 'ind1' => '3', 'ind2' => '0', 'subfields' => [
              { '6' => '246-02' },
              { 'a' => 'Национальные и международные проекты развития на евразийском пространстве и перспективы их сопряжения' }
            ] } }
          ]
        }
      end

      it 'returns separate alternative titles' do
        expect(build).to eq([
                              {
                                value: 'Nat͡sionalʹnye i mezhdunarodnye proekty razvitii͡a na evraziĭskom prostranstve i perspektivy ikh sopri͡azhenii͡a', type: 'alternative'
                              },
                              {
                                value: 'Национальные и международные проекты развития на евразийском пространстве и перспективы их сопряжения', type: 'alternative'
                              }
                            ])
      end
    end
  end
end
