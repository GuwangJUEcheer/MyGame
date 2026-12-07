package com.mxw.uifl.controls.jingMai
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.mai.MaiStatistic;
   import com.mxw.data.utils.DataProtector;
   import com.mxw.uifl.base.managers.EventManager;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.utils.Dictionary;
   
   public class JingMaiSource
   {
      
      public static const MAI_DATA_CHANGED:String = "maiDataChanged";
      
      public static const MAX_MAI:int = 4;
      
      public static const MAI_LENGTH:int = 8;
      
      public static const SHOU_LI_JIAN_LIMIT_LEVEL:int = 15;
      
      private var _throughWindow:ThroughAllMaiWindow;
      
      private var _chongMaiWindow:ChongMaiWindow;
      
      private var _totalPointDic:Dictionary;
      
      public var isOpenShouLiJian:Boolean;
      
      private var _maiData:MaiStatistic;
      
      private var _dataProtector:DataProtector;
      
      public var progressView:Sprite;
      
      private var _isShouLiJianPopUp:Boolean = false;
      
      public function JingMaiSource()
      {
         super();
         this._dataProtector = new DataProtector(5);
      }
      
      public static function getInstance() : JingMaiSource
      {
         return InstanceManager.createSingletonInstance(JingMaiSource);
      }
      
      public function set shouLiJianLevel(param1:int) : void
      {
         this._dataProtector.writeIndex(1,param1);
      }
      
      public function getBaMenImage(param1:int) : ByteArrayImage
      {
         var _loc4_:Object = null;
         var _loc2_:ByteArrayImage = new ByteArrayImage();
         var _loc3_:Object = ImgUtil.getImg(ImgType.UIBmp,"BaMen");
         switch(param1)
         {
            case 0:
               _loc4_ = ObjectAccessor.getFromObject(_loc3_,["biaoBamen","value"]);
               break;
            case 1:
               _loc4_ = ObjectAccessor.getFromObject(_loc3_,["liBamen","value"]);
               break;
            case 2:
               _loc4_ = ObjectAccessor.getFromObject(_loc3_,["hunBamen","value"]);
               break;
            case 3:
               _loc4_ = ObjectAccessor.getFromObject(_loc3_,["yinBamen","value"]);
               break;
            case 4:
               _loc4_ = ObjectAccessor.getFromObject(_loc3_,["yinBamen","value"]);
         }
         _loc2_.data = _loc4_;
         return _loc2_;
      }
      
      public function set shouLiJianRealLevel(param1:int) : void
      {
         this._dataProtector.writeIndex(4,param1);
      }
      
      public function getShouLiJianLevel(param1:int, param2:int) : int
      {
         return param2 - 4 * (param1 - 1);
      }
      
      public function getMaiSuccessPoint(param1:int, param2:MaiStatistic) : int
      {
         if(Boolean(param2) && Boolean(param2.explodedPointMap[param1]))
         {
            return param2.explodedPointMap[param1] - 1;
         }
         return -1;
      }
      
      public function get shouLiJianXingYunValue() : int
      {
         return this._dataProtector.readIndex(3);
      }
      
      public function updateData() : void
      {
         if(API.client)
         {
            API.client.requestMaiStatistics();
         }
      }
      
      public function showThroughWindow() : void
      {
         if(this._throughWindow)
         {
            this._throughWindow.onCloseBtnClick(null);
            this._throughWindow = null;
         }
         this._throughWindow = new ThroughAllMaiWindow();
         this._throughWindow.setLocationCenter();
         API.ui.content.setDOShow2(this._throughWindow,true);
         this._throughWindow.updateView();
      }
      
      public function getJingMaiStatus() : int
      {
         if(this._maiData)
         {
            if(this._maiData.totalExplodedPointCount == this._maiData.totalPointCount)
            {
               return this._maiData.listId;
            }
            return -1;
         }
         return -1;
      }
      
      public function set shouLiJianXingYunValue(param1:int) : void
      {
         this._dataProtector.writeIndex(3,param1);
      }
      
      public function get isShouLiJianFull() : Boolean
      {
         return this.isFull(this.shouLiJianLevel,this.shouLiJianStage);
      }
      
      public function get maiData() : MaiStatistic
      {
         return this._maiData;
      }
      
      public function get shouLiJianMaster() : int
      {
         return this._dataProtector.readIndex(2);
      }
      
      public function getMaiSource(param1:int, param2:MaiStatistic) : Object
      {
         var _loc3_:Object = ImgUtil.getImg(ImgType.Mai,"" + (param2 ? param2.listId : 0));
         return ObjectAccessor.getFromObject(_loc3_,["mai","" + param1]);
      }
      
      public function getJingMaiTongRenRatio() : int
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Mai,"info");
         return _loc1_.itemprob;
      }
      
      public function getMaiPointSource(param1:int, param2:MaiStatistic) : Array
      {
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc7_:Object = null;
         var _loc8_:JingMaiInfoData = null;
         var _loc3_:Array = new Array();
         if(param2)
         {
            _loc4_ = ImgUtil.getImg(ImgType.Mai,"" + param2.listId);
            _loc5_ = ObjectAccessor.getFromObject(_loc4_,["mai","" + param1,"pts"]);
            _loc6_ = 0;
            for each(_loc7_ in _loc5_)
            {
               _loc8_ = new JingMaiInfoData();
               _loc8_.name = _loc7_.name;
               _loc8_.maiId = param1;
               _loc8_.pointId = _loc6_;
               _loc8_.strengthProp = _loc7_.attr;
               _loc8_.strengthValue = _loc7_.value;
               _loc8_.zhenqi = _loc7_.zq;
               _loc8_.ratio = _loc7_.prob;
               _loc3_.push(_loc8_);
               _loc6_++;
            }
         }
         return _loc3_;
      }
      
      public function getThroughMaiNumber() : int
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc7_:Object = null;
         if(!this._maiData)
         {
            return 0;
         }
         var _loc1_:int = 0;
         if(this._totalPointDic == null)
         {
            this._totalPointDic = new Dictionary();
            _loc2_ = this._maiData.listId;
            _loc3_ = ImgUtil.getImg(ImgType.Mai,"" + _loc2_);
            _loc3_ = _loc3_["mai"];
            for(_loc4_ in _loc3_)
            {
               _loc5_ = ObjectAccessor.getFromObject(_loc3_[_loc4_],["pts"]);
               _loc6_ = 0;
               for each(_loc7_ in _loc5_)
               {
                  _loc6_++;
               }
               this._totalPointDic[_loc4_] = _loc6_;
            }
         }
         for(_loc4_ in this._totalPointDic)
         {
            if(Boolean(this._maiData.explodedPointMap[_loc4_]) && this._totalPointDic[_loc4_] == this._maiData.explodedPointMap[_loc4_])
            {
               _loc1_++;
            }
         }
         return _loc1_ + this._maiData.listId * MAI_LENGTH;
      }
      
      public function getMaxShouLiJianLevel(param1:int) : int
      {
         return 4 * param1;
      }
      
      public function getShouLiJianSkin(param1:int, param2:int) : Object
      {
         var _loc3_:Object = ImgUtil.getImg(ImgType.UIBmp,"ShouLiJian");
         return ObjectAccessor.getFromObject(_loc3_,["stage" + param1,param2 + ""]);
      }
      
      public function checkMemory() : Boolean
      {
         return this._dataProtector.checkMemory();
      }
      
      public function get shouLiJianStage() : int
      {
         return this._dataProtector.readIndex(0);
      }
      
      public function onAnQi_stageupResult(param1:int, param2:Boolean) : void
      {
         if(param1 == 1)
         {
            API.ui.addNotice(param2 ? LangUtil.get("SHOULIJIAN_JIN_JIE_USE_FAKE_SUCCESS") : CN.COMMON_JIN_JIE_SUCCESS_PRPMPT);
         }
         else if(param1 == 0)
         {
            API.ui.addNotice(param2 ? LangUtil.get("SHOULIJIAN_JIN_JIE_USE_FAKE_FAIL") : CN.COMMON_JIN_JIE_FAIL_PRPMPT);
         }
         var _loc3_:ThroughShouLiJianWindow = API.ui.content.windowMap[UIConfig.THROUGH_SHOU_LI_JIAN_WINDOW];
         if(_loc3_)
         {
            _loc3_.toPoResult(param1);
         }
      }
      
      public function set maiData(param1:MaiStatistic) : void
      {
         this._maiData = param1;
         EventManager.dispatchEvent(new Event(MAI_DATA_CHANGED));
      }
      
      public function get shouLiJianRealLevel() : int
      {
         return this._dataProtector.readIndex(4);
      }
      
      public function getZongLanString(param1:MaiStatistic) : Array
      {
         var _loc2_:Array = null;
         var _loc3_:String = null;
         var _loc4_:* = null;
         var _loc5_:* = null;
         if(param1)
         {
            _loc3_ = "<font color=\'#ff9100\'>" + CN.JINGMAI_SOURCE_SAY_1 + "<br/></font>" + this.getCurrentMaiProps(param1);
            _loc4_ = "<font color=\'#00ff00\'>" + CN.JINGMAI_SOURCE_SAY_2 + "</font><br/>" + "<font color=\'#ff9100\'>" + CN.JINGMAI_SOURCE_SAY_3 + "</font><br/>";
            _loc5_ = "<font color=\'#CF944E\'>" + CN.JINGMAI_SOURCE_SAY_4 + " </font><br/>";
            _loc5_ += "<font color=\'#fff000\'>" + CN.replaceString(CN.JINGMAI_SOURCE_SAY_5,param1.totalExpGainCount) + "<br/>";
            _loc5_ += CN.replaceString(CN.JINGMAI_SOURCE_SAY_6,param1.totalExpGain) + "</font>";
            _loc2_ = [_loc3_,_loc4_,_loc5_];
         }
         return _loc2_;
      }
      
      public function get shouLiJianLevel() : int
      {
         return this._dataProtector.readIndex(1);
      }
      
      public function getPropString(param1:String, param2:*) : String
      {
         var _loc3_:* = "";
         if(param1 == "maxhp")
         {
            _loc3_ = CN.JINGMAI_SOURCE_HP + "+";
         }
         else if(param1 == "maxmp")
         {
            _loc3_ = CN.CHARACTOR_MP + "+";
         }
         else if(param1 == "def")
         {
            _loc3_ = CN.ITEM_ATTR_NAME_DEF + "+";
         }
         else if(param1 == "atk")
         {
            _loc3_ = CN.ITEM_ATTR_NAME_ATK + "+";
         }
         else if(param1 == "avd")
         {
            _loc3_ = CN.ITEM_ATTR_NAME_AVD + "+";
         }
         else if(param1 == "bsk")
         {
            _loc3_ = CN.ITEM_ATTR_NAME_BSK + "+";
         }
         else
         {
            _loc3_ = param1 + "+";
         }
         return _loc3_ + param2;
      }
      
      public function getTroughMaiString(param1:int) : String
      {
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc2_:* = "";
         var _loc3_:Object = ImgUtil.getImg(ImgType.Mai,"" + param1);
         _loc3_ = ObjectAccessor.getFromObject(_loc3_,"mai");
         var _loc4_:Dictionary = new Dictionary(true);
         if(_loc3_)
         {
            for each(_loc5_ in _loc3_)
            {
               if(_loc4_[_loc5_["attr"]])
               {
                  _loc4_[_loc5_["attr"]] += int(_loc5_["value"]);
               }
               else
               {
                  _loc4_[_loc5_["attr"]] = int(_loc5_["value"]);
               }
               for each(_loc6_ in _loc5_.pts)
               {
                  if(_loc4_[_loc6_["attr"]])
                  {
                     _loc4_[_loc6_["attr"]] += int(_loc6_["value"]);
                  }
                  else
                  {
                     _loc4_[_loc6_["attr"]] = int(_loc6_["value"]);
                  }
               }
            }
            _loc2_ = "<font color=\'#ffffff\'>" + CN.CHARACTOR_ATK + "：" + _loc4_.atk + " " + CN.CHARACTOR_DEF + "：" + _loc4_.def + "  " + CN.CHARACTOR_BSK + "：" + _loc4_.bsk + "  " + CN.CHARACTOR_AVD + "：" + _loc4_.avd + "<br/>" + CN.MAX_HP + "：" + _loc4_.maxhp + "  " + CN.MAX_MP + "：" + _loc4_.maxmp + "</font>";
         }
         return _loc2_;
      }
      
      public function set shouLiJianMaster(param1:int) : void
      {
         this._dataProtector.writeIndex(2,param1);
      }
      
      public function getJingMaiTongRen() : ItemData
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Mai,"info");
         return ItemFactory.createSingleItem(_loc1_.itemid);
      }
      
      public function onShouLiJianTriggleChanged() : void
      {
         API.ui.content.charWindow.updateShouLiJianTriggle();
      }
      
      public function onAnQi_updateStatus(param1:int, param2:int, param3:int, param4:Boolean) : void
      {
         this.shouLiJianStage = param1;
         this.shouLiJianLevel = param2;
         this.shouLiJianMaster = param3;
         this.isOpenShouLiJian = param4;
         this.shouLiJianRealLevel = 4 * (param1 - 1) + param2;
         API.ui.content.charWindow.updateShouLiJianView();
         var _loc5_:ShouLiJianTiShengWindow = API.ui.content.windowMap[UIConfig.SHOU_LI_JIAN_TI_SHENG_WINDOW];
         if(_loc5_)
         {
            _loc5_.updateView(param1,this.shouLiJianRealLevel,param3);
         }
         var _loc6_:ThroughShouLiJianWindow = API.ui.content.windowMap[UIConfig.THROUGH_SHOU_LI_JIAN_WINDOW];
         if(_loc6_)
         {
            _loc6_.updateView(param1,this.shouLiJianRealLevel,param3);
         }
      }
      
      public function onAnQi_updateZhuFu(param1:int) : void
      {
         this.shouLiJianXingYunValue = param1;
         var _loc2_:ThroughShouLiJianWindow = API.ui.content.windowMap[UIConfig.THROUGH_SHOU_LI_JIAN_WINDOW];
         if(_loc2_)
         {
            _loc2_.updateXingYunValue(param1);
         }
      }
      
      public function updateMai(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:Object = null;
         this.showChongMaiProgress(false);
         if(Boolean(this._maiData) && this._maiData.listId == param1)
         {
            if(param3 == 0 || this._maiData.explodedPointMap[param2] && this._maiData.explodedPointMap[param2] == param3)
            {
               this.chongMaiFailHandler();
            }
            this._maiData.explodedPointMap[param2] = param3;
            EventManager.dispatchEvent(new Event(MAI_DATA_CHANGED));
            _loc4_ = API.ui.content;
            if(_loc4_.skillWindow)
            {
               _loc4_.skillWindow.refreshUpgradeState();
               _loc4_.skillWindow.refreshDetailData();
            }
         }
         else
         {
            this.chongMaiFailHandler();
         }
      }
      
      public function showChongMaiProgress(param1:Boolean) : void
      {
         if(this.progressView)
         {
            this.progressView.visible = param1;
         }
      }
      
      public function getTroughConfig() : Object
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Mai,"info");
         return ObjectAccessor.getFromObject(_loc1_,["levelup",this.maiData.listId + 1 + ""]);
      }
      
      public function showChongMaiWindow(param1:JingMaiInfoData) : void
      {
         if(!this._chongMaiWindow)
         {
            this._chongMaiWindow = new ChongMaiWindow();
         }
         this._chongMaiWindow.showWindow(param1);
      }
      
      public function get ce() : Boolean
      {
         return this._dataProtector.ce;
      }
      
      public function isFull(param1:int, param2:int) : Boolean
      {
         var _loc5_:Object = null;
         var _loc3_:Object = ImgUtil.getImg(ImgType.Etc,"AnQi");
         var _loc4_:Object = ObjectAccessor.getFromObject(_loc3_,"stage" + param2);
         if(_loc4_)
         {
            _loc5_ = _loc4_.levels[4];
            if(_loc5_)
            {
               if(param1 >= 4 && this.shouLiJianMaster >= _loc5_.master_max)
               {
                  return true;
               }
            }
         }
         return false;
      }
      
      public function getMaiNames(param1:MaiStatistic) : Array
      {
         var _loc2_:int = param1 ? param1.listId : 0;
         var _loc3_:Array = [];
         switch(_loc2_)
         {
            case 0:
               _loc3_ = [CN.JINGMAI_SOURCE_ZONGLAN,CN.JINGMAI_SOURCE_KAI_MEN,CN.JINGMAI_SOURCE_XIU_MEN,CN.JINGMAI_SOURCE_SHENG_MEN,CN.JINGMAI_SOURCE_SHANG_MEN,CN.JINGMAI_SOURCE_DU_MEN,CN.JINGMAI_SOURCE_JING_MEN,CN.JINGMAI_SOURCE_JING_MEN_2,CN.JINGMAI_SOURCE_SI_MEN];
               break;
            case 1:
               _loc3_ = [CN.JINGMAI_SOURCE_ZONGLAN,CN.JINGMAI_SOURCE_LI_KAI_MEN,CN.JINGMAI_SOURCE_LI_XIU_MEN,CN.JINGMAI_SOURCE_LI_SHENG_MEN,CN.JINGMAI_SOURCE_LI_SHANG_MEN,CN.JINGMAI_SOURCE_LI_DU_MEN,CN.JINGMAI_SOURCE_LI_JING_MEN,CN.JINGMAI_SOURCE_LI_JING_MEN_2,CN.JINGMAI_SOURCE_LI_SI_MEN];
               break;
            case 2:
               _loc3_ = [CN.JINGMAI_SOURCE_ZONGLAN,CN.JINGMAI_SOURCE_HUN_KAI_MEN,CN.JINGMAI_SOURCE_HUN_XIU_MEN,CN.JINGMAI_SOURCE_HUN_SHENG_MEN,CN.JINGMAI_SOURCE_HUN_SHANG_MEN,CN.JINGMAI_SOURCE_HUN_DU_MEN,CN.JINGMAI_SOURCE_HUN_JING_MEN,CN.JINGMAI_SOURCE_HUN_JING_MEN_2,CN.JINGMAI_SOURCE_HUN_SI_MEN];
               break;
            case 3:
               _loc3_ = [CN.JINGMAI_SOURCE_ZONGLAN,LangUtil.get("JINGMAI_SOURCE_YIN_KAI_MEN"),LangUtil.get("JINGMAI_SOURCE_YIN_XIU_MEN"),LangUtil.get("JINGMAI_SOURCE_YIN_SHENG_MEN"),LangUtil.get("JINGMAI_SOURCE_YIN_SHANG_MEN"),LangUtil.get("JINGMAI_SOURCE_YIN_DU_MEN"),LangUtil.get("JINGMAI_SOURCE_YIN_QUAN_MEN"),LangUtil.get("JINGMAI_SOURCE_YIN_JING_MEN"),LangUtil.get("JINGMAI_SOURCE_YIN_SI_MEN")];
               break;
            case 4:
               _loc3_ = [CN.JINGMAI_SOURCE_ZONGLAN,LangUtil.get("JINGMAI_SOURCE_XIAN_KAI_MEN"),LangUtil.get("JINGMAI_SOURCE_XIAN_XIU_MEN"),LangUtil.get("JINGMAI_SOURCE_XIAN_SHENG_MEN"),LangUtil.get("JINGMAI_SOURCE_XIAN_SHANG_MEN"),LangUtil.get("JINGMAI_SOURCE_XIAN_DU_MEN"),LangUtil.get("JINGMAI_SOURCE_XIAN_QUAN_MEN"),LangUtil.get("JINGMAI_SOURCE_XIAN_JING_MEN"),LangUtil.get("JINGMAI_SOURCE_XIAN_SI_MEN")];
               break;
            default:
               _loc3_ = [];
         }
         return _loc3_;
      }
      
      public function getShouLiJianConfigure(param1:int) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"AnQi");
         return ObjectAccessor.getFromObject(_loc2_,"stage" + param1);
      }
      
      public function set shouLiJianStage(param1:int) : void
      {
         this._dataProtector.writeIndex(0,param1);
      }
      
      private function chongMaiFailHandler() : void
      {
         if(this._chongMaiWindow)
         {
            this._chongMaiWindow.update();
         }
      }
      
      public function getCurrentMaiProps(param1:MaiStatistic) : String
      {
         var _loc2_:* = "";
         if(param1)
         {
            _loc2_ = "<font color=\'#ffffff\'>" + CN.CHARACTOR_ATK + "：" + param1.totalAttrGain.getAtk() + " " + CN.CHARACTOR_DEF + "：" + param1.totalAttrGain.getDef() + "  " + CN.CHARACTOR_BSK + "：" + param1.totalAttrGain.getBsk() + "  " + CN.CHARACTOR_AVD + "：" + param1.totalAttrGain.getAvd() + "<br/>" + CN.MAX_HP + "：" + param1.totalAttrGain.getMaxHp() + "  " + CN.MAX_MP + "：" + param1.totalAttrGain.getMaxMp() + "</font>";
         }
         return _loc2_;
      }
   }
}

