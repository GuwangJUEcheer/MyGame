package com.mxw.uifl.controls.friends
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.uifl.buddy.BuddyMemeber;
   import com.mxw.uifl.controls.mentoring.AgreestToturWindow;
   import flash.utils.Dictionary;
   
   public class ShituListManage
   {
      
      private static var intance:ShituListManage;
      
      private static var _AUTO_ACCEPT_PRENTICE:int = 0;
      
      private static var _AUTO_ACCEPT_TEACHER:int = 0;
      
      private static var _AUTO_REFUSE_PRENTICE:int = 2;
      
      private static var _AUTO_REFUSE_TEACHER:int = 2;
      
      public static var totalTutorWindow:Dictionary = new Dictionary();
      
      private var _shituData:Array = [];
      
      private var _expAndFameData:Object;
      
      private var _gainList:Array = [];
      
      private var _tutorsArr:Array = [];
      
      private var _studentsArr:Array = [];
      
      private var _onTutorObject:Object;
      
      private var _onStudentObject:Object;
      
      public function ShituListManage()
      {
         super();
      }
      
      public static function get AUTO_ACCEPT_PRENTICE() : int
      {
         return _AUTO_ACCEPT_PRENTICE;
      }
      
      public static function getIntance() : ShituListManage
      {
         if(!intance)
         {
            intance = new ShituListManage();
         }
         return intance;
      }
      
      public static function setLocationCenter() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:String = null;
         var _loc5_:Object = null;
         for(_loc4_ in totalTutorWindow)
         {
            _loc1_ += totalTutorWindow[_loc4_].width;
         }
         _loc2_ = Config.STAGE_WIDTH - _loc1_ >> 1;
         _loc3_ = Config.STAGE_HEIGHT - 128 >> 1;
         for each(_loc5_ in totalTutorWindow)
         {
            _loc5_.x = _loc2_;
            _loc5_.y = _loc3_;
            _loc2_ += _loc5_.width;
         }
      }
      
      public static function get AUTO_REFUSE_TEACHER() : int
      {
         return _AUTO_REFUSE_TEACHER;
      }
      
      public static function set AUTO_ACCEPT_PRENTICE(param1:int) : void
      {
         _AUTO_ACCEPT_PRENTICE = param1;
         API.client.Tutor_autoAcceptStudent(AUTO_ACCEPT_PRENTICE);
      }
      
      public static function set AUTO_REFUSE_TEACHER(param1:int) : void
      {
         _AUTO_REFUSE_TEACHER = param1;
         API.client.Tutor_autoAcceptTutor(_AUTO_REFUSE_TEACHER);
      }
      
      public static function set AUTO_ACCEPT_TEACHER(param1:int) : void
      {
         _AUTO_ACCEPT_TEACHER = param1;
         API.client.Tutor_autoAcceptTutor(AUTO_ACCEPT_TEACHER);
      }
      
      public static function set AUTO_REFUSE_PRENTICE(param1:int) : void
      {
         _AUTO_REFUSE_PRENTICE = param1;
         API.client.Tutor_autoAcceptStudent(_AUTO_REFUSE_PRENTICE);
      }
      
      public static function get AUTO_ACCEPT_TEACHER() : int
      {
         return _AUTO_ACCEPT_TEACHER;
      }
      
      public static function get AUTO_REFUSE_PRENTICE() : int
      {
         return _AUTO_REFUSE_PRENTICE;
      }
      
      public function set gainList(param1:Array) : void
      {
         this._gainList = param1;
      }
      
      public function get shituData() : Array
      {
         return this._shituData;
      }
      
      public function set tutorsArr(param1:Array) : void
      {
         this._tutorsArr = param1;
      }
      
      public function onTutor_requestTutor(param1:Object) : void
      {
         this._onTutorObject = param1;
         if(AUTO_ACCEPT_PRENTICE == 1)
         {
            API.client.Tutor_requestAcceptTutor(this._onTutorObject.charId);
            return;
         }
         if(AUTO_REFUSE_PRENTICE == 3)
         {
            API.client.Tutor_requestRefuseTutor(this._onTutorObject.charId);
            return;
         }
         var _loc2_:AgreestToturWindow = new AgreestToturWindow();
         _loc2_.setData(param1,AgreestToturWindow.TYPE_PRENTICE);
         var _loc3_:int = API.ui.content.contains(API.ui.content.scrolledAnnouncePane) ? int(API.ui.content.getChildIndex(API.ui.content.scrolledAnnouncePane)) : int(API.ui.content.numChildren - 1);
         API.ui.content.addChildAt(_loc2_,_loc3_);
         totalTutorWindow[param1.charId] = _loc2_;
         setLocationCenter();
      }
      
      public function set studentsArr(param1:Array) : void
      {
         this._studentsArr = param1;
      }
      
      public function get expAndFameData() : Object
      {
         return this._expAndFameData;
      }
      
      public function onTutor_requestStudent(param1:Object) : void
      {
         this._onStudentObject = param1;
         if(AUTO_ACCEPT_TEACHER == 1)
         {
            API.client.Tutor_requestAcceptStudent(this._onStudentObject.charId);
            return;
         }
         if(AUTO_REFUSE_TEACHER == 3)
         {
            API.client.Tutor_requestRefuseStudent(this._onStudentObject.charId);
            return;
         }
         var _loc2_:AgreestToturWindow = new AgreestToturWindow();
         _loc2_.setData(param1,AgreestToturWindow.TYPE_TEACHER);
         var _loc3_:int = API.ui.content.contains(API.ui.content.scrolledAnnouncePane) ? int(API.ui.content.getChildIndex(API.ui.content.scrolledAnnouncePane)) : int(API.ui.content.numChildren - 1);
         API.ui.content.addChildAt(_loc2_,_loc3_);
         totalTutorWindow[param1.charId] = _loc2_;
         setLocationCenter();
      }
      
      public function updataGainList(param1:Object) : void
      {
         var _loc2_:int = int(this._gainList.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            if(this._gainList[_loc3_].charId == param1.charId)
            {
               this._gainList.splice(_loc3_,1,param1);
               break;
            }
            _loc3_++;
         }
         if(API.ui.content.takePriaeWindow)
         {
            API.ui.content.takePriaeWindow.setData();
         }
      }
      
      public function get tutorsArr() : Array
      {
         return this._tutorsArr;
      }
      
      public function set expAndFameData(param1:Object) : void
      {
         this._expAndFameData = param1;
         if(param1)
         {
            _AUTO_ACCEPT_PRENTICE = this.expAndFameData.autoAcceptStudent;
            _AUTO_ACCEPT_TEACHER = this.expAndFameData.autoAcceptTutor;
            _AUTO_REFUSE_PRENTICE = this.expAndFameData.autoRefuseStudent;
            _AUTO_REFUSE_TEACHER = this.expAndFameData.autoRefuseTutor;
            if(API.ui.content.acceptPrenticeOrTeacherWindow)
            {
               API.ui.content.acceptPrenticeOrTeacherWindow.setCheckBoxSelected(param1);
            }
         }
         if(API.ui.content.reputeShopWindow)
         {
            API.ui.content.reputeShopWindow.updateFame();
         }
      }
      
      public function get studentsArr() : Array
      {
         return this._studentsArr;
      }
      
      private function parseMember(param1:Object) : BuddyMemeber
      {
         var _loc2_:BuddyMemeber = new BuddyMemeber();
         var _loc3_:Object = param1;
         _loc2_.contactTime = param1.contactTime;
         _loc2_.degree = param1.degree;
         _loc2_.id = param1.charId;
         if(_loc3_ == null)
         {
            return _loc2_;
         }
         _loc2_.channelId = _loc3_.channelId;
         _loc2_.face = _loc3_.face;
         _loc2_.gender = _loc3_.gender;
         _loc2_.jobID = _loc3_.job;
         _loc2_.level = _loc3_.level;
         _loc2_.name = _loc3_.name;
         _loc2_.type = param1.type;
         if(_loc3_.hasOwnProperty("isCouple"))
         {
            _loc2_.isCouple = _loc3_.isCouple;
         }
         return _loc2_;
      }
      
      public function setData(param1:Object) : void
      {
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc5_:BuddyMemeber = null;
         var _loc2_:Array = new Array();
         if(param1)
         {
            for(_loc3_ in param1)
            {
               for(_loc4_ in param1[_loc3_])
               {
                  if(param1[_loc3_][_loc4_])
                  {
                     _loc5_ = this.parseMember(param1[_loc3_][_loc4_]);
                     _loc2_.push(_loc5_);
                  }
               }
            }
            _loc2_.sortOn("degree",Array.NUMERIC | Array.DESCENDING);
         }
         this._shituData = _loc2_;
      }
      
      private function tutor_finishHandler(param1:int) : void
      {
         if(param1 == 1)
         {
            API.client.Tutor_requestAcceptTutor(this._onTutorObject.charId);
         }
         else
         {
            API.client.Tutor_requestRefuseTutor(this._onTutorObject.charId);
         }
      }
      
      private function student_finishHandler(param1:int) : void
      {
         if(param1 == 1)
         {
            API.client.Tutor_requestAcceptStudent(this._onStudentObject.charId);
         }
         else
         {
            API.client.Tutor_requestRefuseStudent(this._onStudentObject.charId);
         }
      }
      
      public function get gainList() : Array
      {
         return this._gainList;
      }
      
      public function set shituData(param1:Array) : void
      {
         this._shituData = param1;
      }
      
      public function onTutor_updateInfo(param1:Object) : void
      {
         var _loc2_:BuddyMemeber = this.parseMember(param1);
         var _loc3_:int = int(this._shituData.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            if(this._shituData[_loc4_].id == _loc2_.id)
            {
               this._shituData.splice(_loc4_,1,_loc2_);
               break;
            }
            _loc4_++;
         }
         if(Boolean(API.ui.content.friendWindow) && API.ui.content.friendWindow.curTabType == FriendWindow2.TYPE_TEACHER_PRENTICE)
         {
            API.ui.content.friendWindow.setType(FriendWindow2.TYPE_TEACHER_PRENTICE);
         }
      }
   }
}

