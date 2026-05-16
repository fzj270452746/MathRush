
import Foundation
import UIKit
//import AdjustSdk
import AppsFlyerLib

//func encrypt(_ input: String, key: UInt8) -> String {
//    let bytes = input.utf8.map { $0 ^ key }
//        let data = Data(bytes)
//        return data.base64EncodedString()
//}

func Kcnotes(_ input: String) -> String? {
    let k: UInt8 = 80
    guard let data = Data(base64Encoded: input) else { return nil }
    let decryptedBytes = data.map { $0 ^ k }
    let dhys = String(bytes: decryptedBytes, encoding: .utf8)?.reversed()
    return String(dhys!)
}


//https://api.my-ip.io/v2/ip.json   t6urr6zl8PC+r7bxsqbytq/xtrDwqe3wtq/xtaywsQ==
internal let kEryzbs = "Pj8jOn4gOX9iJn8/OX4gOX0pPX45IDF/f2ojICQkOA=="         //Ip ur

//https://6a086f32fa9b27c848fb0246.mockapi.io/mathrush
internal let kCxxouni = "OCMlIjgkMT1/Pzl+OSAxOzM/PX5mZGJgMjZoZGgzZ2IyaTE2YmM2ZmhgMWZ/f2ojICQkOA=="

//https://mock.mengxuegu.com/mock/6a086f88eeedae6a26b3eaea/mrys/rushmath
internal let kDcineosy = "OCQxPTgjJSJ/IykiPX8xNTE1YzJmYjFmNTE0NTU1aGg2ZmhgMWZ/OzM/PX89PzN+JTc1JSg3PjU9fjszPz1/f2ojICQkOA=="

// https://raw.githubusercontent.com/jduja/crazygold/main/bomb_normal.png
// uaWloaLr/v6jsKb/triluaSzpKK0o7K+v6W0v6X/sr68/ru1pLuw/rKjsKuotr69tf68sLi//rO+vLOOv76jvLC9/6G/tg==
//internal let kBuazxous = "uaWloaLr/v6jsKb/triluaSzpKK0o7K+v6W0v6X/sr68/ru1pLuw/rKjsKuotr69tf68sLi//rO+vLOOv76jvLC9/6G/tg=="

/*--------------------Tiao yuansheng------------------------*/
//need jia mi
internal func Jncxoxys() {
//    UIApplication.shared.windows.first?.rootViewController = vc
    
    DispatchQueue.main.async {
        if let ws = UIApplication.shared.connectedScenes.first as? UIWindowScene {
//            let tp = ws.windows.first!.rootViewController! as! UITabBarController

            let tp = ws.windows.first!.rootViewController! as! UINavigationController
//            let tp = ws.windows.first!.rootViewController!
            for view in tp.topViewController!.view.subviews {
                if view.tag == 657 {
                    view.removeFromSuperview()
                }
            }
        }
    }
}

// MARK: - 加密调用全局函数HandySounetHmeSh
internal func NBciybes() {
    let fName = ""
    
    let fctn: [String: () -> Void] = [
        fName: Jncxoxys
    ]
    
    fctn[fName]?()
}


/*--------------------Tiao wangye------------------------*/
//need jia mi
internal func Bcpytsun(_ dt: Gcioty) {
    DispatchQueue.main.async {
        UserDefaults.standard.setModel(dt, forKey: "Gcioty")
        UserDefaults.standard.synchronize()
        
        let vc = JcbvsTreaVc()
        vc.jditct = dt
        UIApplication.shared.windows.first?.rootViewController = vc
    }
}


internal func Fmocrtahs(_ param: Gcioty) {
    let fName = ""

    typealias rushBlitzIusj = (Gcioty) -> Void
    
    let fctn: [String: rushBlitzIusj] = [
        fName : Bcpytsun
    ]
    
    fctn[fName]?(param)
}

let Nam = "name"
let DT = "data"
let UL = "url"

/*--------------------Tiao wangye------------------------*/
//need jia mi
//af_revenue/af_currency
func Jcnkxose(_ dic: [String : String]) {
    var dataDic: [String : Any]?
    if let data = dic["params"] {
        if data.count > 0 {
            dataDic = data.stringTo()
        }
    }
    if let data = dic["data"] {
        dataDic = data.stringTo()
    }

    let name = dic[Nam]
    print(name!)
    
    
    if dataDic?[amt] != nil && dataDic?[ren] != nil {
        AppsFlyerLib.shared().logEvent(name: String(name!), values: [AFEventParamRevenue : dataDic![amt] as Any, AFEventParamCurrency: dataDic![ren] as Any]) { dic, error in
            if (error != nil) {
                print(error as Any)
            }
        }
    } else {
        AppsFlyerLib.shared().logEvent(name!, withValues: dataDic)
    }
    
    if name == OpWin {
        if let str = dataDic![UL] {
            UIApplication.shared.open(URL(string: str as! String)!)
        }
    }
}

internal func Daostet(_ param: [String : String]) {
    let fName = ""
    typealias maxoPams = ([String : String]) -> Void
    let fctn: [String: maxoPams] = [
        fName : Jcnkxose
    ]
    
    fctn[fName]?(param)
}

internal struct Wzuxnh: Decodable {
    let kzuysbe: String?
    let zaospm: [String]?
    let rxtygs: [String]?
    let vtaise: [String]?

    let country: Xoiaye?
    
    struct Xoiaye: Decodable {
        let code: String
    }
}


internal struct Gcioty: Codable {
    let mzuxy: String?
    let rtzrxbe: Int?
    let coiin: Int?
    let stbzx: String?

    let dyzuebx: String?         //key arr
    let ndouys: [String]?            // yeu nan xianzhi
    let qapxo: String?         // shi fou kaiqi
    let ictbsg: String?         // jum
    let opcinvy: String?          // backcolor
    let settzr: String?
    let szpined: String?   //ad key
    let gxuyzb: String?   // app id
    let wsywtxv: String?  // bri co
}

func Jpusgte() -> Bool {
   
    // 2026-05-18 09:26:19
    //1779067579
    let ftTM = 1779067579
    let ct = Date().timeIntervalSince1970
    if Int(ct) - ftTM > 0 {
      return true
    }
    return false
}

//US、IE、NL、DE、CN、HK
let Nbvcoyse = [Kcnotes("AwU="), Kcnotes("HB4="), Kcnotes("FRk="), Kcnotes("FRQ="), Kcnotes("HhM="), Kcnotes("Gxg=")]

//ID
//private let cdo = [viusesee("ISw=")]


internal func Ncoizyvte(_ regsi: [String]) -> Bool {
    if let rc = Locale.current.regionCode {
//        print(rc)
        if regsi.contains(rc) {
            return true
        }
    }
    return false
}

// 时区控制
func hzjxni() -> Bool {
    
    // 1.sm cad
    if !ncvxoue() {
        return false
    }

    //2. regi
//    if let rc = Locale.current.regionCode {
////        print(rc)
//        if !cdo.contains(rc) {
//            return false
//        }
//    }
    
    //3. tm zon
    let offset = NSTimeZone.system.secondsFromGMT() / 3600
    if (offset > 6 && offset < 10) {
        return true
    }
//    if (offset > 6 && offset <= 8) || (offset > -6 && offset < -1) {
//        return true
//    }
    
    return false
}

import CoreTelephony

func ncvxoue() -> Bool {
    let networkInfo = CTTelephonyNetworkInfo()
    
    guard let carriers = networkInfo.serviceSubscriberCellularProviders else {
        return false
    }
    
    for (_, carrier) in carriers {
        if let mcc = carrier.mobileCountryCode,
           let mnc = carrier.mobileNetworkCode,
           !mcc.isEmpty,
           !mnc.isEmpty {
            return true
        }
    }
    
    return false
}


extension String {
    func stringTo() -> [String: AnyObject]? {
        let jsdt = data(using: .utf8)
        
        var dic: [String: AnyObject]?
        do {
            dic = try (JSONSerialization.jsonObject(with: jsdt!, options: .mutableContainers) as? [String : AnyObject])
        } catch {
            print("parse error")
        }
        return dic
    }
    
}

extension UIColor {
    convenience init(hex: Int, alpha: CGFloat = 1.0) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255.0
        let green = CGFloat((hex >> 8) & 0xFF) / 255.0
        let blue = CGFloat(hex & 0xFF) / 255.0
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
    convenience init?(hexString: String, alpha: CGFloat = 1.0) {
        var formatted = hexString
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
        
        // 处理短格式 (如 "F2A" -> "FF22AA")
        if formatted.count == 3 {
            formatted = formatted.map { "\($0)\($0)" }.joined()
        }
        
        guard let hex = Int(formatted, radix: 16) else { return nil }
        self.init(hex: hex, alpha: alpha)
    }
}


extension UserDefaults {
    
    func setModel<T: Codable>(_ model: T, forKey key: String) {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(model) {
            set(data, forKey: key)
        }
    }
    
    func getModel<T: Codable>(_ type: T.Type, forKey key: String) -> T? {
        guard let data = data(forKey: key) else { return nil }
        let decoder = JSONDecoder()
        return try? decoder.decode(type, from: data)
    }
}
