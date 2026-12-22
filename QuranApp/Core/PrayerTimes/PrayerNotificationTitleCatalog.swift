//
//  PrayerNotificationTitleCatalog.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 22/12/2026.
//

import Foundation

struct PrayerNotificationPair {
    let title: String
    let description: String
}

struct PrayerNotificationTitleCatalog {

    static func localizedPair(slot: PrayerSlot,
                               kind: PrayerNotificationKind,
                               dayKey: String,
                               isArabic: Bool) -> PrayerNotificationPair {
        let variant = abs(dayIndex(forDayKey: dayKey)) % 3
        return isArabic
            ? arabicPairs(slot: slot, kind: kind)[variant]
            : englishPairs(slot: slot, kind: kind)[variant]
    }

    static func localizedTitle(slot: PrayerSlot,
                                kind: PrayerNotificationKind,
                                dayKey: String,
                                isArabic: Bool) -> String {
        localizedPair(slot: slot, kind: kind, dayKey: dayKey, isArabic: isArabic).title
    }

    // MARK: - Day Index

    private static func dayIndex(forDayKey dayKey: String) -> Int {
        let components = dayKey.split(separator: "-").compactMap { Int($0) }
        guard components.count == 3 else { return 0 }

        let year = components[0]
        let month = components[1]
        let day = components[2]
        let monthShift = (14 - month) / 12
        let shiftedYear = year + 4800 - monthShift
        let shiftedMonth = month + 12 * monthShift - 3

        return day + (153 * shiftedMonth + 2) / 5 + 365 * shiftedYear
            + shiftedYear / 4 - shiftedYear / 100 + shiftedYear / 400 - 32045
    }

    // MARK: - Arabic

    private static func arabicPairs(slot: PrayerSlot, kind: PrayerNotificationKind) -> [PrayerNotificationPair] {
        switch kind {
        case .adhan: return arabicAdhanPairs(slot: slot)
        case .iqamah: return arabicIqamahPairs(slot: slot)
        case .reminder: return arabicReminderPairs(slot: slot)
        }
    }

    private static func arabicAdhanPairs(slot: PrayerSlot) -> [PrayerNotificationPair] {
        switch slot {
        case .fajr: return [
            .init(title: "موعد صلاة الفجر",   description: "من صلى الصبح فهو في ذمة الله"),
            .init(title: "نداء صلاة الفجر",    description: "تجتمع ملائكة الليل والنهار في صلاة الفجر"),
            .init(title: "وقت صلاة الفجر",    description: "ركعتا الفجر خير من الدنيا وما فيها")
        ]
        case .dhuhr: return [
            .init(title: "موعد صلاة الظهر",   description: "الصلاة على وقتها أحب الأعمال إلى الله"),
            .init(title: "وقت صلاة الظهر",    description: "أرحنا بها يا بلال"),
            .init(title: "حان وقت الظهر",     description: "من حافظ على الصلاة كانت له نوراً وبرهاناً ونجاة")
        ]
        case .asr: return [
            .init(title: "موعد صلاة العصر",   description: "حافظوا على الصلوات والصلاة الوسطى"),
            .init(title: "وقت صلاة العصر",    description: "من صلى البردين دخل الجنة"),
            .init(title: "حان وقت العصر",     description: "من ترك صلاة العصر فقد حبط عمله")
        ]
        case .maghrib: return [
            .init(title: "موعد صلاة المغرب",  description: "صلوا قبل المغرب ركعتين لمن شاء"),
            .init(title: "وقت صلاة المغرب",   description: "الدعاء بين الأذان والإقامة لا يرد"),
            .init(title: "حان وقت المغرب",    description: "أرحنا بها يا بلال")
        ]
        case .isha: return [
            .init(title: "موعد صلاة العشاء",  description: "من صلى العشاء في جماعة فكأنما قام نصف الليل"),
            .init(title: "وقت صلاة العشاء",   description: "من صلى العشاء والفجر في جماعة كان كقيام ليلة"),
            .init(title: "حان وقت العشاء",    description: "أثقل صلاة على المنافقين صلاة العشاء والفجر")
        ]
        case .duha: return [
            .init(title: "صلاة الضحى",       description: "أوصاني خليلي بركعتي الضحى"),
            .init(title: "وقت صلاة الضحى",   description: "ابن آدم اركع لي من أول النهار أربع ركعات أكفك آخره"),
            .init(title: "حان وقت الضحى",    description: "ركعتان من الضحى تجزئان عن ثلاثمائة وستين صدقة")
        ]
        case .jumuah: return [
            .init(title: "صلاة الجمعة",      description: "خير يوم طلعت عليه الشمس يوم الجمعة"),
            .init(title: "نداء الجمعة",       description: "فاسعوا إلى ذكر الله وذروا البيع"),
            .init(title: "يوم الجمعة",        description: "في الجمعة ساعة لا يردّ فيها دعاء")
        ]
        case .sunrise: return [
            .init(title: "وقت شروق الشمس",   description: "ركعتان من الضحى تجزئان عن ثلاثمائة وستين صدقة"),
            .init(title: "شروق شمس اليوم",   description: "ابن آدم اركع لي من أول النهار أربع ركعات أكفك آخره"),
            .init(title: "إشراقة يوم جديد",  description: "صلاة الأوابين حين ترمض الفصال")
        ]
        case .lastThirdOfNight: return [
            .init(title: "ثلث الليل الأخير", description: "ينزل ربنا كل ليلة فيقول: من يدعوني فأستجيب له؟"),
            .init(title: "وقت قيام الليل",   description: "من يسألني فأعطيه، من يستغفرني فأغفر له"),
            .init(title: "تأهب للثلث الأخير", description: "أفضل الصلاة بعد الفريضة صلاة الليل")
        ]
        case .surahAlKahf: return [
            .init(title: "وقت سورة الكهف",   description: "من قرأ الكهف يوم الجمعة أضاء له نور بين الجمعتين"),
            .init(title: "قراءة سورة الكهف", description: "من حفظ عشر آيات من أول الكهف عصم من الدجال"),
            .init(title: "تأهب لسورة الكهف", description: "من قرأ سورة الكهف أضاء له نور إلى البيت العتيق")
        ]
        }
    }

    private static func arabicIqamahPairs(slot: PrayerSlot) -> [PrayerNotificationPair] {
        switch slot {
        case .fajr: return [
            .init(title: "إقامة صلاة الفجر",         description: "من صلى العشاء والفجر في جماعة كان كقيام ليلة"),
            .init(title: "حان وقت إقامة الفجر",       description: "أثقل صلاة على المنافقين صلاة الفجر والعشاء"),
            .init(title: "أقيمت الآن صلاة الفجر",    description: "إن قرآن الفجر كان مشهوداً")
        ]
        case .dhuhr: return [
            .init(title: "إقامة صلاة الظهر",         description: "أرحنا بها يا بلال"),
            .init(title: "حان وقت إقامة الظهر",       description: "من حافظ على أربع قبل الظهر وأربع بعدها حرمه الله على النار"),
            .init(title: "أقيمت الآن صلاة الظهر",    description: "جعلت قرة عيني في الصلاة")
        ]
        case .asr: return [
            .init(title: "إقامة صلاة العصر",         description: "الصلاة الوسطى هي صلاة العصر"),
            .init(title: "حان وقت إقامة العصر",       description: "رحم الله امرأ صلى قبل العصر أربعاً"),
            .init(title: "أقيمت الآن صلاة العصر",    description: "من حافظ عليها كان له أجره مرتين")
        ]
        case .maghrib: return [
            .init(title: "إقامة صلاة المغرب",        description: "أرحنا بها يا بلال"),
            .init(title: "حان وقت إقامة المغرب",      description: "جعلت قرة عيني في الصلاة"),
            .init(title: "أقيمت الآن صلاة المغرب",   description: "الدعاء بين الأذان والإقامة لا يرد")
        ]
        case .isha: return [
            .init(title: "إقامة صلاة العشاء",        description: "أرحنا بها يا بلال"),
            .init(title: "حان وقت إقامة العشاء",      description: "من صلى العشاء في جماعة فكأنما قام نصف الليل"),
            .init(title: "أقيمت الآن صلاة العشاء",   description: "من بات طاهراً بات في شعاره ملك")
        ]
        case .jumuah: return [
            .init(title: "إقامة صلاة الجمعة",        description: "فاسعوا إلى ذكر الله وذروا البيع"),
            .init(title: "حان وقت إقامة الجمعة",      description: "خير يوم طلعت عليه الشمس يوم الجمعة"),
            .init(title: "أقيمت الآن صلاة الجمعة",   description: "في الجمعة ساعة لا يردّ فيها دعاء")
        ]
        default:
            return arabicAdhanPairs(slot: slot)
        }
    }

    private static func arabicReminderPairs(slot: PrayerSlot) -> [PrayerNotificationPair] {
        switch slot {
        case .fajr: return [
            .init(title: "اقتربت صلاة الفجر", description: "الصلاة خير من النوم"),
            .init(title: "اقترب موعد الفجر",  description: "من صلى البردين دخل الجنة"),
            .init(title: "تأهب لصلاة الفجر", description: "لن يلج النار أحد صلى قبل طلوع الشمس")
        ]
        case .dhuhr: return [
            .init(title: "اقتربت صلاة الظهر", description: "الصلاة الخمس كفارة لما بينهن ما لم تغش الكبائر"),
            .init(title: "اقترب موعد الظهر",  description: "صلاة الجماعة تفضل صلاة الفذ بسبع وعشرين درجة"),
            .init(title: "تأهب لصلاة الظهر", description: "من توضأ فأسبغ الوضوء ثم مشى إلى المكتوبة غفر له")
        ]
        case .asr: return [
            .init(title: "اقتربت صلاة العصر", description: "من فاتته صلاة العصر فكأنما وتر أهله وماله"),
            .init(title: "اقترب موعد العصر",  description: "لن يلج النار أحد صلى قبل غروب الشمس"),
            .init(title: "تأهب لصلاة العصر", description: "تجتمع ملائكة الليل والنهار في صلاة العصر")
        ]
        case .maghrib: return [
            .init(title: "اقتربت صلاة المغرب", description: "إذا قدم العشاء فابدؤوا به قبل صلاة المغرب"),
            .init(title: "اقترب موعد المغرب",  description: "جعلت قرة عيني في الصلاة"),
            .init(title: "تأهب لصلاة المغرب", description: "الصلاة الخمس كفارة لما بينهن")
        ]
        case .isha: return [
            .init(title: "اقتربت صلاة العشاء", description: "لو يعلمون ما فيهما لأتوهما ولو حبواً"),
            .init(title: "اقترب موعد العشاء",  description: "من شهد العشاء في جماعة كان له قيام نصف ليلة"),
            .init(title: "تأهب لصلاة العشاء", description: "أرحنا بها يا بلال")
        ]
        case .jumuah: return [
            .init(title: "اقتربت صلاة الجمعة", description: "فاسعوا إلى ذكر الله وذروا البيع"),
            .init(title: "يوم الجمعة",          description: "خير يوم طلعت عليه الشمس يوم الجمعة"),
            .init(title: "تأهب لصلاة الجمعة",  description: "في الجمعة ساعة لا يردّ فيها دعاء")
        ]
        default:
            return arabicAdhanPairs(slot: slot)
        }
    }

    // MARK: - English

    private static func englishPairs(slot: PrayerSlot, kind: PrayerNotificationKind) -> [PrayerNotificationPair] {
        switch kind {
        case .adhan: return englishAdhanPairs(slot: slot)
        case .iqamah: return englishIqamahPairs(slot: slot)
        case .reminder: return englishReminderPairs(slot: slot)
        }
    }

    private static func englishAdhanPairs(slot: PrayerSlot) -> [PrayerNotificationPair] {
        switch slot {
        case .fajr: return [
            .init(title: "Fajr Prayer Time",   description: "Whoever prays Fajr is under Allah's protection"),
            .init(title: "Fajr Prayer Call",   description: "Angels gather at Fajr and Asr prayers"),
            .init(title: "Fajr Time is Here",  description: "Fajr Sunnah is better than the world and all it contains")
        ]
        case .dhuhr: return [
            .init(title: "Dhuhr Prayer Time",  description: "Prayer on time is the most beloved act to Allah"),
            .init(title: "Dhuhr Prayer Call",  description: "Give us rest through it, O Bilal"),
            .init(title: "Dhuhr Time is Here", description: "The prayer is a light, evidence and salvation")
        ]
        case .asr: return [
            .init(title: "Asr Prayer Time",    description: "Guard the prayers, especially the middle prayer"),
            .init(title: "Asr Prayer Call",    description: "Whoever prays the two cool prayers enters Paradise"),
            .init(title: "Asr Time is Here",   description: "Whoever misses Asr has had his deeds nullified")
        ]
        case .maghrib: return [
            .init(title: "Maghrib Prayer Time", description: "Pray two rak'ahs before Maghrib for those who wish"),
            .init(title: "Maghrib Prayer Call", description: "Du'a between adhan and iqamah is not rejected"),
            .init(title: "Maghrib Time is Here", description: "Give us rest through it, O Bilal")
        ]
        case .isha: return [
            .init(title: "Isha Prayer Time",   description: "Praying Isha in congregation is like half the night"),
            .init(title: "Isha Prayer Call",   description: "Praying Isha and Fajr in congregation is like all night"),
            .init(title: "Isha Time is Here",  description: "The heaviest prayer on hypocrites is Isha and Fajr")
        ]
        case .duha: return [
            .init(title: "Duha Prayer Time",   description: "My beloved advised me to pray Duha"),
            .init(title: "Time for Duha",       description: "Pray four rak'ahs at the start of the day, I will suffice you"),
            .init(title: "Duha Prayer",         description: "Two Duha rak'ahs count for 360 acts of charity")
        ]
        case .jumuah: return [
            .init(title: "Jumu'ah Prayer",     description: "The best day the sun has ever risen upon is Friday"),
            .init(title: "Friday Prayer Call", description: "Hasten to the remembrance of Allah and leave all trade"),
            .init(title: "Jumu'ah Time",        description: "Friday holds an hour in which no du'a is rejected")
        ]
        case .sunrise: return [
            .init(title: "Sunrise Time",        description: "Two Duha rak'ahs count for 360 acts of charity"),
            .init(title: "Morning Sunrise",     description: "Pray four rak'ahs at the start of the day, I will suffice you"),
            .init(title: "A New Day's Dawn",    description: "The prayer of the devout is at the heat of the day")
        ]
        case .lastThirdOfNight: return [
            .init(title: "The Last Third of Night", description: "Our Lord descends and says: Who will call upon Me?"),
            .init(title: "Time for Night Prayer",   description: "Who will ask Me so I may give? Who will seek forgiveness?"),
            .init(title: "Prepare for Last Third",  description: "The best prayer after the obligatory is the night prayer")
        ]
        case .surahAlKahf: return [
            .init(title: "Time for Surah Al-Kahf", description: "Reciting Al-Kahf on Friday lights the way between two Fridays"),
            .init(title: "Recite Al-Kahf",          description: "Memorising ten verses of Al-Kahf protects from the Dajjal"),
            .init(title: "Al-Kahf Reminder",        description: "Reciting Al-Kahf lights the way to the Sacred House")
        ]
        }
    }

    private static func englishIqamahPairs(slot: PrayerSlot) -> [PrayerNotificationPair] {
        switch slot {
        case .fajr: return [
            .init(title: "Fajr Prayer Iqamah",    description: "Praying Isha and Fajr in congregation is like all night"),
            .init(title: "Time for Fajr Iqamah",  description: "The heaviest prayer on hypocrites is Fajr and Isha"),
            .init(title: "Fajr is Established",   description: "The recitation at Fajr is ever witnessed")
        ]
        case .dhuhr: return [
            .init(title: "Dhuhr Prayer Iqamah",   description: "Give us rest through it, O Bilal"),
            .init(title: "Time for Dhuhr Iqamah", description: "Four before Dhuhr and four after shield from Hellfire"),
            .init(title: "Dhuhr is Established",  description: "My comfort lies in prayer")
        ]
        case .asr: return [
            .init(title: "Asr Prayer Iqamah",     description: "The middle prayer is the Asr prayer"),
            .init(title: "Time for Asr Iqamah",   description: "May Allah have mercy on whoever prays four before Asr"),
            .init(title: "Asr is Established",    description: "Whoever guards it receives its full reward")
        ]
        case .maghrib: return [
            .init(title: "Maghrib Prayer Iqamah",    description: "Give us rest through it, O Bilal"),
            .init(title: "Time for Maghrib Iqamah",  description: "My comfort lies in prayer"),
            .init(title: "Maghrib is Established",   description: "Du'a between adhan and iqamah is not rejected")
        ]
        case .isha: return [
            .init(title: "Isha Prayer Iqamah",    description: "Give us rest through it, O Bilal"),
            .init(title: "Time for Isha Iqamah",  description: "Praying Isha in congregation is like half the night"),
            .init(title: "Isha is Established",   description: "Whoever sleeps in purity, an angel stays with them")
        ]
        case .jumuah: return [
            .init(title: "Jumu'ah Iqamah",          description: "Hasten to the remembrance of Allah and leave all trade"),
            .init(title: "Time for Jumu'ah Iqamah", description: "The best day the sun has ever risen upon is Friday"),
            .init(title: "Jumu'ah is Established",  description: "Friday holds an hour in which no du'a is rejected")
        ]
        default:
            return englishAdhanPairs(slot: slot)
        }
    }

    private static func englishReminderPairs(slot: PrayerSlot) -> [PrayerNotificationPair] {
        switch slot {
        case .fajr: return [
            .init(title: "Fajr is Approaching", description: "Prayer is better than sleep"),
            .init(title: "Fajr Time is Near",   description: "Whoever prays the two cool prayers enters Paradise"),
            .init(title: "Prepare for Fajr",    description: "No one who prays before sunrise will enter Hellfire")
        ]
        case .dhuhr: return [
            .init(title: "Dhuhr is Approaching", description: "The five prayers expiate what lies between them"),
            .init(title: "Dhuhr Time is Near",   description: "Prayer in congregation is 27 degrees better"),
            .init(title: "Prepare for Dhuhr",    description: "Perfect your wudu and walk calmly to the prayer")
        ]
        case .asr: return [
            .init(title: "Asr is Approaching", description: "Missing Asr is like losing one's family and wealth"),
            .init(title: "Asr Time is Near",   description: "No one who prays before sunset will enter Hellfire"),
            .init(title: "Prepare for Asr",    description: "Angels of day and night gather at Asr prayer")
        ]
        case .maghrib: return [
            .init(title: "Maghrib is Approaching", description: "If dinner is served, begin with it before Maghrib"),
            .init(title: "Maghrib Time is Near",   description: "My comfort lies in prayer"),
            .init(title: "Prepare for Maghrib",    description: "The five prayers expiate what lies between them")
        ]
        case .isha: return [
            .init(title: "Isha is Approaching", description: "If only they knew its reward, they would come crawling"),
            .init(title: "Isha Time is Near",   description: "Attending Isha in congregation is like half the night"),
            .init(title: "Prepare for Isha",    description: "Give us rest through it, O Bilal")
        ]
        case .jumuah: return [
            .init(title: "Jumu'ah is Approaching", description: "Hasten to the remembrance of Allah and leave all trade"),
            .init(title: "Jumu'ah Time is Near",   description: "The best day the sun has ever risen upon is Friday"),
            .init(title: "Prepare for Jumu'ah",    description: "Friday holds an hour in which no du'a is rejected")
        ]
        default:
            return englishAdhanPairs(slot: slot)
        }
    }
}
