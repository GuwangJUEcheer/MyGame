package com.mxw.uifl.controls.renJu
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.StringTool;
   
   public class RenJuManager
   {
      
      private static const BASE_ITEM_ID:int = 65000001;
      
      private static const KAI_GUANG_ITEM_ID:int = 65000002;
      
      public var _itemPos:int;
      
      public var _itemId:int;
      
      public var kaiGuangNeedInfo:RenJuKaiGuangInfo;
      
      private var etcReady:Boolean = false;
      
      private var renJuName:String = "";
      
      public function RenJuManager()
      {
         super();
      }
      
      public static function getInstance() : RenJuManager
      {
         return InstanceManager.createSingletonInstance(RenJuManager);
      }
      
      public function loadCfg() : void
      {
         if(this.etcReady)
         {
            return;
         }
         this.kaiGuangNeedInfo = new RenJuKaiGuangInfo();
         this.loadKaiGuangNeedInfo();
         this.loadRenJuAttrInfo();
         this.etcReady = true;
         this.updateInfo();
      }
      
      public function getDescText() : String
      {
         if(this.renJuName.length <= 0)
         {
            this.renJuName = StringTool.getItemString(BASE_ITEM_ID);
         }
         return "<font color=\"#fcc399\">" + this.renJuName + "为特别忍具，尚未完全觉醒。<br/></font><font color=\"#00ff00\">完成开光后，可进一步释放忍具的潜力。<br/></font><font color=\"#ff0000\">开光成功后，忍具将从基础形态进阶为开光形态。</font>";
      }
      
      public function getLabelText() : String
      {
         var _loc1_:String = this.renJuName.length > 0 ? this.renJuName : StringTool.getItemString(BASE_ITEM_ID);
         var _loc2_:String = this.kaiGuangNeedInfo.kgChuiId > 0 ? StringTool.getItemString(this.kaiGuangNeedInfo.kgChuiId) : "灵器开光锤";
         var _loc3_:String = this.kaiGuangNeedInfo.kgShiId > 0 ? StringTool.getItemString(this.kaiGuangNeedInfo.kgShiId) : "灵器开光石";
         return "<font color=\"#FFDC35\">开光条件：<br/></font><font color=\"#FFFFFF\">\t\t拥有【" + _loc1_ + "】<br/><br/></font><font color=\"#FFDC35\">开光后加成：<br/></font><font color=\"#FFFFFF\">\t\t攻击 +" + this.kaiGuangNeedInfo.kgAtk + "\t\t\t血量上限 +" + this.kaiGuangNeedInfo.kgMxHp + "<br/>\t\t世界忍术等级 +" + this.kaiGuangNeedInfo.worldSkillLevel + "\t\t职业忍术等级 +" + this.kaiGuangNeedInfo.jobSkillLevel + "<br/><br/></font><font color=\"#FFDC35\">开光消耗：<br/></font><font color=\"#00ff00\">\t\t" + _loc2_ + this.kaiGuangNeedInfo.kgChuiCnt + "把，" + _loc3_ + this.kaiGuangNeedInfo.kgShiCnt + "颗<br/><br/></font><font color=\"#FFDC35\">开光成功率：<br/></font><font color=\"#FFFFFF\">\t\t100%</font>";
      }
      
      public function onRenJuKaiGuangResult(param1:int) : void
      {
         if(param1 == 1)
         {
            this._itemId = KAI_GUANG_ITEM_ID;
         }
         if(this.kgWindow)
         {
            this.kgWindow.handleKaiGuangResult(param1);
         }
      }
      
      private function updateInfo() : void
      {
         if(this.kgWindow)
         {
            this.kgWindow.showInfo();
         }
      }
      
      private function loadKaiGuangNeedInfo() : void
      {
         var _loc1_:Object = this.findNamedNode(ImgUtil.getImg(ImgType.Etc,"RenJu"),"kaiguang");
         if(_loc1_)
         {
            this.applyKaiGuangNeedInfo(_loc1_);
         }
         if(!this.hasValidKaiGuangNeedInfo())
         {
            _loc1_ = this.findNamedNode(ImgUtil.getImg(ImgType.Etc,"LingQi"),"kaiguang");
            if(_loc1_)
            {
               this.applyKaiGuangNeedInfo(_loc1_);
            }
         }
      }
      
      private function loadRenJuAttrInfo() : void
      {
         var _loc1_:Object = ObjectAccessor.getFromObject(ImgUtil.getImg(ImgType.RenJu,String(BASE_ITEM_ID)),["info"]);
         var _loc2_:Object = ObjectAccessor.getFromObject(ImgUtil.getImg(ImgType.RenJu,String(KAI_GUANG_ITEM_ID)),["info"]);
         if(!_loc1_ || !_loc2_)
         {
            return;
         }
         var _loc3_:Object = this.decodeString(_loc1_.baseAttr);
         var _loc4_:Object = this.decodeString(_loc2_.baseAttr);
         var _loc5_:Object = this.decodeString(_loc2_.specialAttr);
         this.renJuName = StringTool.getItemString(BASE_ITEM_ID);
         this.kaiGuangNeedInfo.kgAtk = int(_loc4_.atk) - int(_loc3_.atk);
         this.kaiGuangNeedInfo.kgMxHp = int(_loc4_.maxhp) - int(_loc3_.maxhp);
         this.kaiGuangNeedInfo.worldSkillLevel = int(_loc5_.world_skill_level);
         this.kaiGuangNeedInfo.jobSkillLevel = int(_loc5_.job_skill_level);
      }
      
      private function decodeString(param1:String) : Object
      {
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc2_:Object = {};
         if(param1 == null || param1.length <= 0)
         {
            return _loc2_;
         }
         var _loc3_:Array = param1.split(";");
         for each(_loc4_ in _loc3_)
         {
            _loc5_ = _loc4_.split(":");
            if(Boolean(_loc5_) && _loc5_.length >= 2)
            {
               _loc2_[String(_loc5_[0]).toLowerCase()] = int(_loc5_[1]);
            }
         }
         return _loc2_;
      }
      
      private function findNamedNode(param1:Object, param2:String) : Object
      {
         var _loc3_:String = null;
         var _loc4_:Object = null;
         if(!param1)
         {
            return null;
         }
         for(_loc3_ in param1)
         {
            _loc4_ = ObjectAccessor.getFromObject(param1,[_loc3_]);
            if(Boolean(_loc4_) && _loc4_.hasOwnProperty("name") && _loc4_.name == param2)
            {
               return _loc4_;
            }
         }
         return null;
      }
      
      private function applyKaiGuangNeedInfo(param1:Object) : void
      {
         var _loc2_:Array = String(param1.needItemId).split(",");
         var _loc3_:Array = String(param1.needItemCnt).split(",");
         this.kaiGuangNeedInfo.kgChuiId = int(_loc2_[0]);
         this.kaiGuangNeedInfo.kgChuiCnt = int(_loc3_[0]);
         this.kaiGuangNeedInfo.kgShiId = int(_loc2_[1]);
         this.kaiGuangNeedInfo.kgShiCnt = int(_loc3_[1]);
      }
      
      private function hasValidKaiGuangNeedInfo() : Boolean
      {
         return this.kaiGuangNeedInfo.kgChuiId > 0 && this.kaiGuangNeedInfo.kgChuiCnt > 0 && this.kaiGuangNeedInfo.kgShiId > 0 && this.kaiGuangNeedInfo.kgShiCnt > 0;
      }
      
      public function get kgWindow() : RenJuKaiGuangWindow
      {
         if(API.ui.content.renJuKaiGuangWindow)
         {
            return API.ui.content.renJuKaiGuangWindow;
         }
         return null;
      }
   }
}

