package com.mxw.common.tools
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   
   public class ItemType
   {
      
      public static const EQUIPPED:int = -1;
      
      public static const ZhuangBeiPlayer:int = 1;
      
      public static const ZhuangBeiPet:int = 2;
      
      public static const XiaoHaoHp:int = 3;
      
      public static const XiaoHaoMp:int = 4;
      
      public static const XiaoHaoHuoli:int = 5;
      
      public static const JiNengShuPlayer:int = 6;
      
      public static const JiNengShuPet:int = 7;
      
      public static const JiNengCanJuanPlayer:int = 8;
      
      public static const JiNengCanJuanPet:int = 9;
      
      public static const RenWuWuPin:int = 10;
      
      public static const LiBao:int = 11;
      
      public static const CaiLiao:int = 12;
      
      public static const BaoShi:int = 13;
      
      public static const SheLiZi:int = 14;
      
      public static const TeShuWuPin:int = 15;
      
      public static const FuZhuWuPin:int = 16;
      
      public static const ShenQi:int = 17;
      
      public static const BuffWuPin:int = 18;
      
      public static const HunJie:int = 19;
      
      public static const LIngQi:int = 20;
      
      public static const RenJu:int = 65;
      
      public static const KunChong:int = 131;
      
      public static const HuiZhangShi:int = 132;
      
      public static const HuiZhang:int = 141;
      
      public static const Money:int = 90;
      
      public static const LiaoLiCaiLiao:int = 1601;
      
      public static const PetQianLiFu:String = "pet_potent";
      
      public static const TeShuWuPin_Renwujuanzhou:String = "TAN_XIAN";
      
      public static const TeShuWuPin_Bossjuanzhou:String = "BOSS_REEL";
      
      public static const NameStrArray:Array = ["","ZhuangBei_Player","ZhuangBei_Pet","XiaoHao_Hp","XiaoHao_Mp","XiaoHao_Huoli","JiNengShu_Player","JiNengShu_Pet","JiNengCanJuan_Player","JiNengCanJuan_Pet","RenWuWuPin","LiBao","CaiLiao","BaoShi","SheLiZi","TeShuWuPin","FuZhuWuPin","ShenQi","BuffWuPin","HunJie","KunChong","HuiZhangShi","HuiZhang","Money"];
      
      public function ItemType()
      {
         super();
      }
      
      public static function isItemXiaoHaoHuoli(param1:*) : Boolean
      {
         return getTypeFromId(param1) == XiaoHaoHuoli;
      }
      
      public static function isTeshuBossjuanzhou(param1:int) : Boolean
      {
         var _loc2_:String = null;
         if(isItemTeShuWuPin(param1))
         {
            _loc2_ = StringTool.getTeShuWuPinType(param1);
            return _loc2_ == TeShuWuPin_Bossjuanzhou;
         }
         return false;
      }
      
      public static function isItemAPlayerZhuangBei(param1:*) : Boolean
      {
         return getTypeFromId(param1) == ZhuangBeiPlayer;
      }
      
      public static function getDatNameFromId(param1:int) : String
      {
         return getItemStringImgTypeFromId(param1);
      }
      
      public static function isItemCanJingLian(param1:*) : Boolean
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc2_,["changeTaleAttribute"]);
         if(_loc3_)
         {
            return param1 == _loc3_.needItemId;
         }
         return false;
      }
      
      public static function isItemAShenQi(param1:*) : Boolean
      {
         return getTypeFromId(param1) == ShenQi;
      }
      
      public static function isItemAShiZhuang(param1:*) : Boolean
      {
         return getTypeFromId(param1) == ZhuangBeiPlayer && lpad(param1,8).substr(2,2) == "21";
      }
      
      public static function isItemABuffWuPin(param1:*) : Boolean
      {
         return getTypeFromId(param1) == BuffWuPin;
      }
      
      public static function isItemXiaoHao(param1:*) : Boolean
      {
         var _loc2_:Array = [XiaoHaoHp,XiaoHaoMp,XiaoHaoHuoli];
         return _loc2_.indexOf(getTypeFromId(param1)) != -1;
      }
      
      public static function isItemABaoShi(param1:*) : Boolean
      {
         return getTypeFromId(param1) == BaoShi;
      }
      
      public static function getTypeFromId(param1:*) : int
      {
         return parseInt(lpad(param1.toString(),8).substr(0,2));
      }
      
      public static function isItemALiaoLiCaiLiao(param1:*) : Boolean
      {
         return int(param1 / 10000) == ItemType.LiaoLiCaiLiao;
      }
      
      public static function isItemFuZhuWuPin(param1:*) : Boolean
      {
         return getTypeFromId(param1) == FuZhuWuPin;
      }
      
      public static function isItemALingQi(param1:*) : Boolean
      {
         return getTypeFromId(param1) == LIngQi;
      }
      
      public static function isItemARenJu(param1:*) : Boolean
      {
         return getTypeFromId(param1) == RenJu;
      }
      
      public static function isItemAKuFuShenQi(param1:*) : Boolean
      {
         return getTypeFromId(param1) == ShenQi && lpad(param1,8).substr(2,2) == "20";
      }
      
      public static function getTypeName(param1:int) : String
      {
         return param1 > 0 && param1 < NameStrArray.length ? NameStrArray[param1] : null;
      }
      
      public static function isItemXiaoHaoMp(param1:*) : Boolean
      {
         return getTypeFromId(param1) == XiaoHaoMp;
      }
      
      public static function isItemAPetZhuangBei(param1:*) : Boolean
      {
         return getTypeFromId(param1) == ZhuangBeiPet;
      }
      
      public static function isItemMoney(param1:*) : Boolean
      {
         return getTypeFromId(param1) == Money;
      }
      
      public static function isItemAKuaFuTeShuWuPin(param1:*) : Boolean
      {
         return int(String(param1).substr(0,5)) == 15003;
      }
      
      public static function getItemStringImgTypeFromId(param1:int) : String
      {
         var _loc2_:int = getTypeFromId(param1);
         switch(_loc2_)
         {
            case ZhuangBeiPet:
            case ZhuangBeiPlayer:
               return ImgType.ZhuangBei;
            case XiaoHaoHp:
            case XiaoHaoMp:
            case XiaoHaoHuoli:
               return ImgType.XiaoHao;
            case BaoShi:
               return ImgType.BaoShi;
            case CaiLiao:
               return ImgType.CaiLiao;
            case FuZhuWuPin:
            case Money:
               return ImgType.FuZhuWuPin;
            case JiNengCanJuanPet:
            case JiNengCanJuanPlayer:
               return ImgType.JiNengCanJuan;
            case JiNengShuPet:
            case JiNengShuPlayer:
               return ImgType.JinengShu;
            case LiBao:
               return ImgType.LiBao;
            case RenWuWuPin:
               return ImgType.RenWuWuPin;
            case SheLiZi:
               return ImgType.SheLiZi;
            case TeShuWuPin:
               return ImgType.TeShuWuPin;
            case ShenQi:
               return ImgType.ShenQi;
            case BuffWuPin:
               return ImgType.BuffWuPin;
            case HunJie:
               return ImgType.HunJie;
            case LIngQi:
               return ImgType.LingQi;
            case RenJu:
               return ImgType.RenJu;
            default:
               return null;
         }
      }
      
      public static function isItemADaZaoZhuangBei(param1:*) : Boolean
      {
         var _loc2_:Array = [ZhuangBeiPlayer,ZhuangBeiPet];
         return _loc2_.indexOf(getTypeFromId(param1)) != -1;
      }
      
      public static function isTeshuItemRenwujuanzhou(param1:int) : Boolean
      {
         var _loc2_:String = null;
         if(isItemTeShuWuPin(param1))
         {
            _loc2_ = StringTool.getTeShuWuPinType(param1);
            return _loc2_ == TeShuWuPin_Renwujuanzhou;
         }
         return false;
      }
      
      public static function isItemAPetShiZhuang(param1:*) : Boolean
      {
         return getTypeFromId(param1) == ZhuangBeiPet && lpad(param1,8).substr(2,2) == "05";
      }
      
      public static function isHuiZhang(param1:*) : Boolean
      {
         return int(String(param1).substr(0,3)) == HuiZhang;
      }
      
      public static function isItemABaiLianItem(param1:*) : Boolean
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc2_,["forgeAdditive"]);
         if(_loc3_)
         {
            return param1 == _loc3_.needItemId;
         }
         return false;
      }
      
      public static function isItemHuiZhangShi(param1:*) : Boolean
      {
         return int(String(param1).substr(0,3)) == HuiZhangShi;
      }
      
      public static function isItemAKunChong(param1:*) : Boolean
      {
         return String(param1).substr(0,3) == "131";
      }
      
      public static function getTypeNameFromId(param1:int) : String
      {
         var _loc2_:String = null;
         var _loc3_:int = getTypeFromId(param1);
         return getTypeName(_loc3_);
      }
      
      public static function isItemJiNengShuPet(param1:*) : Boolean
      {
         return getTypeFromId(param1) == JiNengShuPet;
      }
      
      public static function isItemAQianLiFu(param1:int) : Boolean
      {
         var _loc2_:String = null;
         if(isItemTeShuWuPin(param1))
         {
            _loc2_ = StringTool.getTeShuWuPinType(param1);
            return _loc2_ == PetQianLiFu;
         }
         return false;
      }
      
      public static function isItemCaiLiao(param1:*) : Boolean
      {
         return getTypeFromId(param1) == CaiLiao;
      }
      
      public static function isItemRenWuWuPin(param1:*) : Boolean
      {
         return getTypeFromId(param1) == RenWuWuPin;
      }
      
      public static function isItemJiNengCanJuan(param1:*) : Boolean
      {
         return getTypeFromId(param1) == JiNengCanJuanPlayer || getTypeFromId(param1) == JiNengCanJuanPet;
      }
      
      public static function isItemJiNengCanJuanPlayer(param1:*) : Boolean
      {
         return getTypeFromId(param1) == JiNengCanJuanPlayer;
      }
      
      public static function lpad(param1:int, param2:int, param3:String = "0") : String
      {
         var _loc4_:String = param1;
         var _loc5_:int = _loc4_.length;
         if(_loc5_ < param2)
         {
            _loc4_ = new Array(param2 - _loc5_ + 1).join(param3) + _loc4_;
         }
         return _loc4_;
      }
      
      public static function isItemXiaoHaoHp(param1:*) : Boolean
      {
         return getTypeFromId(param1) == XiaoHaoHp;
      }
      
      public static function isItemJiNengCanJuanPet(param1:*) : Boolean
      {
         return getTypeFromId(param1) == JiNengCanJuanPet;
      }
      
      public static function isItemTeShuWuPin(param1:*) : Boolean
      {
         return getTypeFromId(param1) == TeShuWuPin;
      }
      
      public static function isItemJiNengShu(param1:*) : Boolean
      {
         return getTypeFromId(param1) == JiNengShuPlayer || getTypeFromId(param1) == JiNengShuPet;
      }
      
      public static function isItemJiNengShuPlayer(param1:*) : Boolean
      {
         return getTypeFromId(param1) == JiNengShuPlayer;
      }
      
      public static function isItemAHunJie(param1:*) : Boolean
      {
         return getTypeFromId(param1) == HunJie;
      }
      
      public static function isItemAZhuangBei(param1:*) : Boolean
      {
         var _loc2_:Array = [ZhuangBeiPlayer,ZhuangBeiPet];
         return _loc2_.indexOf(getTypeFromId(param1)) != -1;
      }
      
      public static function isItemLiBao(param1:*) : Boolean
      {
         return getTypeFromId(param1) == LiBao;
      }
      
      public static function isItemCanDaZao(param1:*) : Boolean
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         var _loc3_:Object = ObjectAccessor.getFromObject(_loc2_,["changeToOrange"]);
         if(_loc3_)
         {
            return param1 == _loc3_.needItemId;
         }
         return false;
      }
   }
}

